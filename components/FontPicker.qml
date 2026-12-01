import QtQuick.Dialogs

Button {
  id: fontSelect

  property string value: ''

  signal accepted(string path)

  border.width: 1
  text: ` ${value.length > 18 ? value.slice(0, 18) + '…' : value}`

  onClicked: fontDialog.open()

  FontDialog {
    id: fontDialog
    onAccepted: fontSelect.accepted(selectedFont.family)
  }
}
