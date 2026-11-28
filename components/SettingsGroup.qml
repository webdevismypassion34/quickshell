import QtQuick
import ".."

Column {
  id: root

  width: parent.width
  spacing: 4

  required property string name
  property var fields: []

  default property alias content: fieldsColumn.data

  function commit() {
    Array.from({
      length: fieldsRepeater.count
    }, (_, i) => fieldsRepeater.itemAt(i)).forEach(item => item.commit())
    root.fields.forEach(f => {
      if (f.target.persistent)
        f.target.persistent[f.field] = f.target[f.field]
    })
  }

  Label {
    text: root.name
    color: Theme.subtext0
    font.pixelSize: Theme.fontSize - 2
  }

  Rectangle {
    color: Theme.darkbg
    radius: Theme.rounding
    width: parent.width
    height: fieldsColumn.height

    Column {
      id: fieldsColumn

      anchors.horizontalCenter: parent.horizontalCenter
      width: parent.width - 32

      Repeater {
        id: fieldsRepeater

        model: root.fields

        SettingsField {
          required property var modelData

          width: parent.width
          height: 52

          target: modelData.target
          field: modelData.field
          setting: modelData.setting
        }
      }
    }
  }

  // ez bottom margin
  Rectangle {
    color: Theme.transparent
    height: 10
    width: 1
  }
}
