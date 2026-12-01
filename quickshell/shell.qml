// Tray menus are Qt platform menus, which need a QApplication; read only at startup
//@ pragma UseQApplication

import Quickshell
import Quickshell.Hyprland
import QtQuick

Scope {
  Variants {
    model: Quickshell.screens

    PanelWindow {
      id: bar
      required property var modelData
      readonly property var monitor: Hyprland.monitorFor(modelData)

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
        anchors {
          left: parent.left
          top: parent.top
          bottom: parent.bottom
          leftMargin: 8
        }
        screen: modelData // pass the screen of the bar
      }

      Text {
        anchors {
          left: workspaces.right
          right: clock.left
          verticalCenter: parent.verticalCenter
          leftMargin: 12
          rightMargin: 16
        }
        color: Theme.subtext
        elide: Text.ElideRight
        text: bar.monitor?.focused ? (Hyprland.activeToplevel?.title ?? "") : ""
      }

      Text {
        id: clock
        anchors.centerIn: parent
        color: Theme.text
        text: Time.time
      }

      Tray {
        id: tray
        anchors {
          right: usage.left
          top: parent.top
          bottom: parent.bottom
          rightMargin: 12
        }
      }

      TextMetrics {
        id: percentWidth
        text: "100%"
      }

      Row {
        id: usage
        anchors {
          right: parent.right
          verticalCenter: parent.verticalCenter
          rightMargin: 16 // matches Workspaces' 8px margin + 8px text padding
        }
        spacing: 12

        Row {
          spacing: 4
          Text { color: Theme.subtext; text: "CPU" }
          Text {
            width: Math.ceil(percentWidth.advanceWidth)
            horizontalAlignment: Text.AlignRight
            color: bar.usageColor(SystemUsage.cpu)
            text: `${SystemUsage.cpu}%`
          }
        }

        Row {
          spacing: 4
          Text { color: Theme.subtext; text: "RAM" }
          Text {
            width: Math.ceil(percentWidth.advanceWidth)
            horizontalAlignment: Text.AlignRight
            color: bar.usageColor(SystemUsage.ram)
            text: `${SystemUsage.ram}%`
          }
        }
      }
    }
  }
}
