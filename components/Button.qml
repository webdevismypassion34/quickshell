import QtQuick
import ".."
import "../animations"

Rectangle {
  id: root

  property string text: "button"
  property color accentColor: Theme.surface0
  property bool hovered: false
  property color hoverColor: accentColor
  property bool active: true
  property color textColor: Theme.fg
  border.width: 0
  border.color: Theme.border

  signal clicked

  radius: Theme.rounding
  color: hovered ? Theme.withOpacity(hoverColor, 1) : Theme.withOpacity(accentColor, 0.6)
  implicitWidth: label.implicitWidth + 30
  implicitHeight: 35

  Behavior on color {
    ColorAnim {}
  }

  Label {
    id: label
    anchors.centerIn: parent
    text: root.text
    color: root.textColor
  }

  MouseArea {
    visible: root.active
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    hoverEnabled: true
    onEntered: root.hovered = true
    onExited: root.hovered = false
    onClicked: root.clicked()
  }
}
