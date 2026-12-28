pragma Singleton

import Quickshell
import QtQuick

// The bar's colors, each one taken from the Catppuccin palette in Catppuccin.qml
Singleton {
  readonly property color background: Catppuccin.base
  readonly property color surface: Catppuccin.surface0
  readonly property color border: Catppuccin.surface1
  readonly property color text: Catppuccin.text
  readonly property color subtext: Catppuccin.subtext0
  readonly property color muted: Catppuccin.overlay0
  readonly property color accent: Catppuccin.mauve
  readonly property color warning: Catppuccin.yellow
  readonly property color critical: Catppuccin.red
}
