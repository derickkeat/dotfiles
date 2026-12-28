// Tray menus are Qt platform menus, which need a QApplication; read only at startup
//@ pragma UseQApplication
// xdgdesktopportal doesn't pass an icon theme to Qt, so point tray icon lookups at Adwaita
//@ pragma IconTheme Adwaita

import Quickshell
import Quickshell.Hyprland
import QtQuick

Scope {
  Connections {
    target: Hyprland
    function onRawEvent(event) {
      // The floating flag is only available in the last IPC snapshot.
      if (event.name === "openwindow" || event.name === "changefloatingmode")
        Hyprland.refreshToplevels()
    }
  }

  Variants {
    model: Quickshell.screens

    PanelWindow {
      id: bar
      required property var modelData
      readonly property var monitor: Hyprland.monitorFor(modelData)
      readonly property var toplevel: monitor?.focused ? Hyprland.activeToplevel : null
      readonly property int edgeMargin: 16
      readonly property int sectionSpacing: 16
      readonly property int windowModeSpacing: 16

      function usageColor(percent) {
        if (percent >= 90) return Theme.critical
        if (percent >= 70) return Theme.warning
        return Theme.text
      }

      screen: modelData
      color: Theme.background

      // make the bar strip across top of the screen
      anchors {
        top: true
        left: true
        right: true
      }

      implicitHeight: 30

      Workspaces {
        id: workspaces
        spacing: 16
        anchors {
          left: parent.left
          top: parent.top
          bottom: parent.bottom
          leftMargin: bar.edgeMargin
        }
        screen: modelData // pass the screen of the bar
      }

      Text {
        id: windowMode
        anchors {
          left: workspaces.right
          verticalCenter: parent.verticalCenter
          leftMargin: bar.windowModeSpacing
        }
        color: Theme.accent
        text: {
          const floating = bar.toplevel?.lastIpcObject?.floating
          if (floating === undefined) return ""
          return floating ? "Windowed" : "Tiled"
        }
      }

      Text {
        anchors {
          left: windowMode.right
          right: clock.left
          verticalCenter: parent.verticalCenter
          leftMargin: bar.windowModeSpacing
          rightMargin: bar.sectionSpacing
        }
        color: Theme.subtext
        elide: Text.ElideRight
        text: bar.toplevel?.title ?? ""
      }

      Text {
        id: clock
        anchors.centerIn: parent
        color: Theme.text
        text: Time.time
      }

      Tray {
        id: tray
        spacing: 16
        anchors {
          right: usage.left
          top: parent.top
          bottom: parent.bottom
          rightMargin: bar.sectionSpacing
        }
      }

      TextMetrics {
        id: percentWidth
        text: "100%"
      }

      Row {
        id: usage
        anchors {
          right: audio.left
          verticalCenter: parent.verticalCenter
          rightMargin: bar.sectionSpacing
        }
        spacing: bar.sectionSpacing

        Row {
          spacing: 8
          Text { color: Theme.subtext; text: "CPU" }
          Text {
            width: Math.ceil(percentWidth.advanceWidth)
            horizontalAlignment: Text.AlignRight
            color: bar.usageColor(SystemUsage.cpu)
            text: `${SystemUsage.cpu}%`
          }
        }

        Row {
          spacing: 8
          Text { color: Theme.subtext; text: "RAM" }
          Text {
            width: Math.ceil(percentWidth.advanceWidth)
            horizontalAlignment: Text.AlignRight
            color: bar.usageColor(SystemUsage.ram)
            text: `${SystemUsage.ram}%`
          }
        }
      }

      AudioControl {
        id: audio
        anchors {
          right: parent.right
          top: parent.top
          bottom: parent.bottom
          rightMargin: bar.edgeMargin
        }
      }
    }
  }
}
