import Quickshell.Services.SystemTray
import Quickshell.Widgets
import QtQuick

// Icons of apps running in the background, such as Discord; click one to bring its window back
Row {
  spacing: 8

  Repeater {
    model: SystemTray.items

    IconImage {
      required property SystemTrayItem modelData // receive the app Repeater gives

      source: modelData.icon
      implicitSize: 16

      MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: parent.modelData.activate()
      }
    }
  }
}
