import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import QtQuick

// Icons of apps running in the background, such as Discord; left-click one to
// bring its window back, right-click it for the app's menu
Row {
  id: root
  spacing: 8

  Repeater {
    model: SystemTray.items

    // As tall as the bar, so the whole height is clickable and the menu opens below the bar
    MouseArea {
      id: button
      required property SystemTrayItem modelData // receive the app Repeater gives

      width: icon.implicitWidth
      height: root.height
      acceptedButtons: Qt.LeftButton | Qt.RightButton
      cursorShape: Qt.PointingHandCursor
      onClicked: mouse => {
        if (mouse.button === Qt.RightButton) menu.open()
        else modelData.activate()
      }

      IconImage {
        id: icon
        anchors.centerIn: parent
        source: button.modelData.icon
        implicitSize: 16
      }

      // The app's own menu, under the button with their right edges lined up
      QsMenuAnchor {
        id: menu
        menu: button.modelData.menu
        anchor.item: button
        anchor.edges: Edges.Bottom | Edges.Right   // attach at the button's bottom-right corner
        anchor.gravity: Edges.Bottom | Edges.Left  // and grow down and to the left from there
      }
    }
  }
}
