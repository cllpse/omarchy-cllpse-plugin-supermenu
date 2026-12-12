import QtQuick
import QtQuick.Shapes
import qs.Commons
import "Squircle.js" as Squircle

// BorderSurface-style layout insets with the same power on fill and stroke.
// Kept in both plugins so either can be installed on its own.
Item {
  id: root
  property real radius: 0
  property real radiusY: radius
  property real power: 2
  property color color: "transparent"
  property alias fillGradient: fillPath.fillGradient
  property var borderSpec: Border.none()
  property real padding: 0
  property real topPadding: padding
  property real rightPadding: padding
  property real bottomPadding: padding
  property real leftPadding: padding

  readonly property real borderTop: Border.top(borderSpec)
  readonly property real borderRight: Border.right(borderSpec)
  readonly property real borderBottom: Border.bottom(borderSpec)
  readonly property real borderLeft: Border.left(borderSpec)
  readonly property real contentTopInset: borderTop + topPadding
  readonly property real contentRightInset: borderRight + rightPadding
  readonly property real contentBottomInset: borderBottom + bottomPadding
  readonly property real contentLeftInset: borderLeft + leftPadding
  readonly property var contours: Squircle.paths(width, height, radius, radiusY, power,
    [borderTop, borderRight, borderBottom, borderLeft])

  Shape {
    anchors.fill: parent
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
      id: fillPath
      strokeWidth: -1
      fillColor: root.color
      PathSvg { path: root.contours.fill }
    }
  }

  Loader {
    anchors.fill: parent
    z: 100000
    active: !Border.isNone(root.borderSpec)
    sourceComponent: Shape {
      preferredRendererType: Shape.CurveRenderer
      readonly property var spec: root.borderSpec.gradient
      readonly property var colors: spec && spec.enabled ? spec.colors : [Border.color(root.borderSpec)]
      readonly property real angle: (spec ? spec.angle : 0) * Math.PI / 180
      readonly property real dx: Math.cos(angle)
      readonly property real dy: Math.sin(angle)
      readonly property real reach: (width * Math.abs(dx) + height * Math.abs(dy)) / 2
      function stop(i) { return colors[Math.min(i, colors.length - 1)] }
      function offset(i) { return Math.min(1, i / Math.max(1, colors.length - 1)) }

      ShapePath {
        strokeWidth: -1
        fillRule: ShapePath.WindingFill
        fillGradient: LinearGradient {
          x1: width / 2 - dx * reach; y1: height / 2 - dy * reach
          x2: width / 2 + dx * reach; y2: height / 2 + dy * reach
          GradientStop { position: offset(0); color: stop(0) }
          GradientStop { position: offset(1); color: stop(1) }
          GradientStop { position: offset(2); color: stop(2) }
          GradientStop { position: offset(3); color: stop(3) }
          GradientStop { position: offset(4); color: stop(4) }
          GradientStop { position: offset(5); color: stop(5) }
          GradientStop { position: offset(6); color: stop(6) }
          GradientStop { position: offset(7); color: stop(7) }
          GradientStop { position: offset(8); color: stop(8) }
          GradientStop { position: offset(9); color: stop(9) }
        }
        PathSvg { path: root.contours.border }
      }
    }
  }
}
