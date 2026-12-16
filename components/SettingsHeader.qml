import QtQuick
import ".."

Item {
  id: root

  width: parent.width
  height: content.height + (root.group ? 8 : 36)

  required property string name
  property bool applyButton: false
  property bool group: false
  signal applyClicked

  Item {
    id: content

    width: parent.width
    height: Math.max(root.applyButton ? applyBtn.height : 0, label.height)

    Label {
      id: label
      text: root.name
      anchors.verticalCenter: parent.verticalCenter
      color: root.group ? Theme.subtext0 : Theme.fg
      font.pixelSize: root.group ? Theme.fontSize - 2 : Theme.fontSize * 2
    }

    Button {
      id: applyBtn
      visible: root.applyButton
      text: 'Apply'
      color: Theme.accent
      textColor: Theme.bg
      anchors {
        verticalCenter: parent.verticalCenter
        right: parent.right
        rightMargin: 8
      }
      onClicked: root.applyClicked()
    }
  }
}
