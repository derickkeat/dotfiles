pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Services.Pipewire
import QtQuick

// Audio icon on the bar with scroll volume, right/middle-click mute, and a popup mixer
Item {
  id: root
  implicitWidth: 24
  implicitHeight: parent ? parent.height : 30

  readonly property PwNode sink: Pipewire.defaultAudioSink
  readonly property PwNode source: Pipewire.defaultAudioSource

  readonly property bool sinkReady: (sink?.ready ?? false) && sink?.audio !== null
  readonly property bool sinkMuted: sinkReady ? sink.audio.muted : false
  readonly property real sinkVolume: sinkReady && !isNaN(sink.audio.volume) ? sink.audio.volume : 0

  readonly property bool sourceReady: (source?.ready ?? false) && source?.audio !== null
  readonly property bool sourceMuted: sourceReady ? source.audio.muted : false
  readonly property real sourceVolume: sourceReady && !isNaN(source.audio.volume) ? source.audio.volume : 0

  // Duplex nodes can be selected for both playback and capture.
  readonly property var sinks: Pipewire.nodes.values.filter(
    n => !n.isStream && (n.type & PwNodeType.AudioSink) === PwNodeType.AudioSink)
  readonly property var sources: Pipewire.nodes.values.filter(
    n => !n.isStream && (n.type & PwNodeType.AudioSource) === PwNodeType.AudioSource)

  // Bind the active sink and source so their volume and mute properties are live and writable
  PwObjectTracker {
    objects: [root.sink, root.source]
  }

  function clampVolume(v) {
    return Math.max(0, Math.min(1, v))
  }

  function stepVolume(node, delta, remainder) {
    if (!node?.ready || !node.audio) return 0
    if (Math.abs(delta.y) <= Math.abs(delta.x)) return remainder

    // One wheel step is 120 units, sometimes split across several events.
    if (remainder * delta.y < 0) remainder = 0
    const total = remainder + delta.y
    const steps = Math.trunc(total / 120)
    if (steps !== 0) node.audio.volume = clampVolume(node.audio.volume + steps * 0.05)
    return total % 120
  }

  function toggleMute(node) {
    if (!node?.ready || !node?.audio) return
    node.audio.muted = !node.audio.muted
  }

  function volumeIcon(muted, volume) {
    if (muted || volume <= 0.005) return "volume-x"
    if (volume < 0.34) return "volume"
    if (volume < 0.67) return "volume-1"
    return "volume-2"
  }

  function micIcon(muted, volume) {
    return (muted || volume <= 0.005) ? "mic-off" : "mic"
  }

  function deviceLabel(node) {
    return node.nickname || node.description || node.name
  }

  Rectangle {
    anchors.centerIn: parent
    width: parent.width
    height: 22
    radius: 4
    color: popup.visible || trigger.containsMouse ? Theme.surface : "transparent"
  }

  SymbolicIcon {
    anchors.centerIn: parent
    name: root.volumeIcon(root.sinkMuted, root.sinkVolume)
    color: popup.visible ? Theme.accent : (root.sinkMuted ? Theme.muted : Theme.text)
  }

  MouseArea {
    id: trigger
    property int wheelRemainder: 0
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    onClicked: mouse => {
      if (mouse.button === Qt.LeftButton) popup.visible = !popup.visible
      else root.toggleMute(root.sink)
    }
    onWheel: wheel => wheelRemainder = root.stepVolume(root.sink, wheel.angleDelta, wheelRemainder)
  }

  TextMetrics {
    id: percentWidth
    text: "100%"
  }

  component VolumeRow: Row {
    id: vrow
    required property PwNode node
    required property bool ready
    required property bool muted
    required property real volume
    required property string iconName

    width: 248
    spacing: 8

    Rectangle {
      width: 24
      height: 24
      radius: 4
      color: muteMouse.containsMouse ? Theme.surface : "transparent"

      SymbolicIcon {
        anchors.centerIn: parent
        name: vrow.iconName
        color: vrow.muted ? Theme.muted : Theme.text
      }

      MouseArea {
        id: muteMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggleMute(vrow.node)
      }
    }

    Item {
      id: slider
      width: vrow.width - 24 - Math.ceil(percentWidth.advanceWidth) - vrow.spacing * 2
      height: 24

      readonly property real clamped: root.clampVolume(vrow.volume)

      Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 4
        radius: 2
        color: Theme.surface

        Rectangle {
          width: parent.width * slider.clamped
          height: parent.height
          radius: parent.radius
          color: vrow.muted ? Theme.muted : Theme.accent
        }
      }

      Rectangle {
        width: 12
        height: 12
        radius: 6
        x: Math.max(0, Math.min(parent.width - width, slider.clamped * parent.width - width / 2))
        anchors.verticalCenter: parent.verticalCenter
        color: vrow.muted ? Theme.subtext : Theme.text
      }

      MouseArea {
        property int wheelRemainder: 0
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        function apply(mouseX) {
          if (!vrow.ready || !vrow.node?.audio) return
          vrow.node.audio.volume = root.clampVolume(mouseX / width)
        }
        onPressed: mouse => apply(mouse.x)
        onPositionChanged: mouse => {
          if (pressed) apply(mouse.x)
        }
        onWheel: wheel => wheelRemainder = root.stepVolume(vrow.node, wheel.angleDelta, wheelRemainder)
      }
    }

    Text {
      width: Math.ceil(percentWidth.advanceWidth)
      anchors.verticalCenter: parent.verticalCenter
      horizontalAlignment: Text.AlignRight
      color: vrow.muted ? Theme.muted : Theme.text
      text: `${Math.round(root.clampVolume(vrow.volume) * 100)}%`
    }
  }

  component DeviceList: Column {
    id: dlist
    required property string title
    required property var devices
    required property PwNode activeNode
    signal chosen(PwNode node)

    width: 248
    spacing: 2

    Text {
      leftPadding: 4
      bottomPadding: 2
      color: Theme.subtext
      font.pixelSize: 11
      text: dlist.title
    }

    Repeater {
      model: dlist.devices

      Rectangle {
        id: drow
        required property PwNode modelData
        readonly property bool active: dlist.activeNode !== null && modelData.id === dlist.activeNode.id

        width: dlist.width
        height: 28
        radius: 6
        color: dmouse.containsMouse ? Theme.surface : "transparent"

        Row {
          anchors {
            left: parent.left
            right: parent.right
            leftMargin: 8
            rightMargin: 8
            verticalCenter: parent.verticalCenter
          }
          spacing: 8

          Rectangle {
            width: 6
            height: 6
            radius: 3
            anchors.verticalCenter: parent.verticalCenter
            color: drow.active ? Theme.accent : "transparent"
          }

          Text {
            width: parent.width - 14
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            color: drow.active ? Theme.text : Theme.subtext
            text: root.deviceLabel(drow.modelData)
          }
        }

        MouseArea {
          id: dmouse
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: dlist.chosen(drow.modelData)
        }
      }
    }
  }

  ControlPopup {
    id: popup
    anchorItem: root
    padding: 10

    Column {
      spacing: 8

      VolumeRow {
        node: root.sink
        ready: root.sinkReady
        muted: root.sinkMuted
        volume: root.sinkVolume
        iconName: root.volumeIcon(root.sinkMuted, root.sinkVolume)
      }

      DeviceList {
        visible: root.sinks.length > 0
        title: "Output"
        devices: root.sinks
        activeNode: root.sink
        onChosen: node => Pipewire.preferredDefaultAudioSink = node
      }

      Rectangle {
        visible: root.source !== null || root.sources.length > 0
        width: 248
        height: 1
        color: Theme.border
      }

      VolumeRow {
        visible: root.source !== null
        node: root.source
        ready: root.sourceReady
        muted: root.sourceMuted
        volume: root.sourceVolume
        iconName: root.micIcon(root.sourceMuted, root.sourceVolume)
      }

      DeviceList {
        visible: root.sources.length > 0
        title: "Input"
        devices: root.sources
        activeNode: root.source
        onChosen: node => Pipewire.preferredDefaultAudioSource = node
      }
    }
  }
}
