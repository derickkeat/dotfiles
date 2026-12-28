import Quickshell
import QtQuick

// Floating popup anchored below a bar control; dismisses on outside click or Escape
PopupWindow {
  id: root
  required property Item anchorItem
  property int padding: 8
  default property alias content: body.data

  color: "transparent"
  grabFocus: true

  anchor.item: anchorItem
  anchor.edges: Edges.Bottom | Edges.Right
  anchor.gravity: Edges.Bottom | Edges.Left

  implicitWidth: frame.implicitWidth
  implicitHeight: frame.implicitHeight

  onVisibleChanged: {
    if (visible) frame.forceActiveFocus()
  }

  Rectangle {
    id: frame
    implicitWidth: body.implicitWidth + root.padding * 2
    implicitHeight: body.implicitHeight + root.padding * 2
    radius: 8
    color: Theme.background
    border.color: Theme.border
    border.width: 1

    Keys.onEscapePressed: root.visible = false

    Item {
      id: body
      anchors.fill: parent
      anchors.margins: root.padding
      implicitWidth: childrenRect.width
      implicitHeight: childrenRect.height
    }
  }
}
