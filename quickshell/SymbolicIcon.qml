import QtQuick
import QtQuick.Effects

// Bundled Lucide SVG icon from quickshell/icons/, tinted to an exact theme color
Item {
  id: root
  required property string name
  property color color: Theme.text
  property int size: 16

  implicitWidth: size
  implicitHeight: size

  Image {
    id: icon
    anchors.fill: parent
    source: Qt.resolvedUrl(`icons/${root.name}.svg`)
    // Rasterize at 2x so strokes stay crisp under fractional display scaling
    sourceSize: Qt.size(root.size * 2, root.size * 2)
    smooth: true
    mipmap: true
    visible: false
  }

  // Lift black currentColor strokes to white first, then tint to the requested color
  MultiEffect {
    anchors.fill: icon
    source: icon
    brightness: 1.0
    colorization: 1.0
    colorizationColor: root.color
  }
}
