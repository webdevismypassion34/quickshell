import QtQuick
import ".."
import "../animations"

Rectangle {
  id: root

  property bool checked: false
  property color accentColor: Theme.accent
  signal toggled(bool checked)

  implicitWidth: 34
  implicitHeight: 20
  radius: height / 2
  color: checked ? accentColor : Theme.surface1

  Behavior on color {
    ColorAnim {}
  }

  Rectangle {
    width: parent.height - 6
    height: width
    radius: width / 2
    color: root.checked ? Theme.bg : Theme.subtext0
    anchors.verticalCenter: parent.verticalCenter
    x: root.checked ? parent.width - width - 3 : 3

    Behavior on x {
      NumberAnim {}
    }
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: {
      root.checked = !root.checked
      root.toggled(root.checked)
    }
  }
}
