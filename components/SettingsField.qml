pragma ComponentBehavior: Bound

import QtQuick
import ".."

Item {
  id: root

  required property var target
  required property string field
  required property var setting

  readonly property bool modified: root.target[root.field] != loader.item.value

  implicitWidth: label.implicitWidth + 5 + loader.implicitWidth
  implicitHeight: Math.max(label.implicitHeight, loader.implicitHeight)

  function commit() {
    root.target[root.field] = loader.item.value
  }

  Label {
    id: label

    anchors.left: parent.left
    anchors.verticalCenter: parent.verticalCenter
    text: root.setting.label

    font.italic: root.modified
  }

  Rectangle {
    color: Theme.accent
    width: 6
    height: width
    radius: Infinity
    visible: root.modified
    anchors {
      left: label.right
      leftMargin: 8
      verticalCenter: label.verticalCenter
    }
  }

  Loader {
    id: loader

    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    width: loader.implicitWidth

    sourceComponent: root.setting.type === 'custom' ? root.setting.component : ({
        slider: sliderComponent,
        toggle: toggleComponent,
        select: selectComponent,
        dir: dirComponent,
        font: fontComponent,
        info: infoComponent
      })[root.setting.type]

    onLoaded: if (root.setting.type === 'custom') loader.item.value = root.target[root.field]

    Component {
      id: sliderComponent

      Slider {
        min: root.setting.data?.min ?? -Infinity
        max: root.setting.data?.max ?? Infinity
        step: root.setting.data?.step ?? 1
        trackWidth: root.setting.data?.width ?? 200
        units: root.setting.data?.units ?? ''
        value: root.target[root.field]
      }
    }

    Component {
      id: toggleComponent

      Toggle {
        readonly property bool value: checked

        checked: root.target[root.field]
      }
    }

    Component {
      id: selectComponent

      Select {
        readonly property string value: currentText

        implicitWidth: root.setting.data?.width ?? 200
        options: root.setting.data?.options ?? []
        currentIndex: options.indexOf(root.target[root.field])
      }
    }

    Component {
      id: dirComponent

      DirSelect {
        value: root.target[root.field]

        onAccepted: path => value = path
      }
    }

    Component {
      id: fontComponent

      FontPicker {
        readonly property string value: currentText

        implicitWidth: root.setting.data?.width ?? 220
        currentIndex: model.indexOf(root.target[root.field])
      }
    }

    Component {
      id: infoComponent

      AnimLabel {
        readonly property var value: text

        text: `${root.target[root.field]}`
      }
    }
  }
}
