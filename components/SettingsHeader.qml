import QtQuick
import ".."

Item {
  id: root

  width: parent.width
  height: content.height + 36

  required property string name
  property bool applyButton: false
  signal applyClicked

  Item {
    id: content

    width: parent.width
    height: Math.max(applyBtn.height, label.height)

    Label {
      id: label
      text: root.name
      anchors.verticalCenter: parent.verticalCenter
      font.pixelSize: Theme.fontSize * 2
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
