import QtQuick
import QtQuick.Effects

Item {
  id: root

  default property alias contentData: content.data
  property color surfaceColor: "#252a2d"
  property color shadowColor: "#171b1d"
  property color highlightColor: "#343a3d"
  property real cornerRadius: 16
  property real contentPadding: 14

  MultiEffect {
    anchors.fill: parent
    source: face
    shadowEnabled: true
    shadowColor: root.highlightColor
    shadowOpacity: 0.32
    shadowBlur: 0.65
    shadowHorizontalOffset: -4
    shadowVerticalOffset: -4
    autoPaddingEnabled: true
  }

  MultiEffect {
    anchors.fill: parent
    source: face
    shadowEnabled: true
    shadowColor: root.shadowColor
    shadowOpacity: 0.62
    shadowBlur: 0.65
    shadowHorizontalOffset: 4
    shadowVerticalOffset: 4
    autoPaddingEnabled: true
  }

  Rectangle {
    id: face
    anchors.fill: parent
    radius: root.cornerRadius
    color: root.surfaceColor
    border.width: 1
    border.color: Qt.rgba(root.highlightColor.r, root.highlightColor.g, root.highlightColor.b, 0.48)
  }

  Rectangle {
    anchors.fill: face
    radius: root.cornerRadius
    color: "transparent"
    border.width: 1
    border.color: root.highlightColor
    opacity: 0.5
  }

  Item {
    id: content
    anchors.fill: parent
    anchors.margins: root.contentPadding
  }
}
