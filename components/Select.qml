pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import "."
import ".."
import "../animations"

ComboBox {
  id: select

  property var options: []
  property bool previewFont: false

  model: options

  implicitWidth: Math.max(background.implicitWidth, contentItem.implicitWidth + leftPadding + rightPadding)
  implicitHeight: Math.max(background.implicitHeight, contentItem.implicitHeight + topPadding + bottomPadding)

  contentItem: Label {
    text: select.displayText
    font.family: select.previewFont ? select.displayText : Theme.fontFamily
    elide: Text.ElideRight
    leftPadding: 8
    topPadding: 8
    bottomPadding: 8
    rightPadding: select.indicator.implicitWidth + 16
  }

  indicator: Label {
    x: select.width - width - 12
    y: select.topPadding + (select.availableHeight - height) / 2
    text: ""
    rotation: (select.popup.visible && !select.popup.exit.running) ? 180 : 0
    color: Theme.fg
    font.pixelSize: 10

    Behavior on rotation {
      NumberAnim {}
    }
  }

  background: Rectangle {
    radius: Theme.rounding
    color: (select.hovered || select.popup.visible) ? Theme.surface0 : Theme.withOpacity(Theme.surface0, 0.6)
    border.color: Theme.border
    border.width: 1

    HoverHandler {
      cursorShape: Qt.PointingHandCursor
    }

    Behavior on color {
      ColorAnim {}
    }
  }

  popup: Popup {
    y: select.height + 4
    width: select.width
    padding: 4

    enter: Transition {
      NumberAnim {
        property: "height"
        from: 0
        to: select.popup.contentHeight + 8
      }
    }

    exit: Transition {
      NumberAnim {
        property: "height"
        from: select.popup.contentHeight + 8
        to: 0
      }
    }

    contentItem: ListView {
      implicitHeight: Math.min(contentHeight, 240)
      model: select.popup.visible ? select.delegateModel : null
      clip: true
    }

    background: Rectangle {
      radius: Theme.rounding
      color: Theme.surface0
      border.color: Theme.border
      border.width: 1
    }
  }

  delegate: ItemDelegate {
    id: del

    required property string modelData
    required property int index

    width: select.width - 8
    highlighted: select.highlightedIndex === index

    contentItem: Label {
      text: del.modelData
      font.family: select.previewFont ? del.modelData : Theme.fontFamily
      color: Theme.fg
      elide: Text.ElideRight
      verticalAlignment: Text.AlignVCenter
      leftPadding: 8
    }

    background: Rectangle {
      radius: 5
      color: del.highlighted ? Theme.surface1 : Theme.surface0

      Behavior on color {
        ColorAnim {}
      }

      HoverHandler {
        cursorShape: Qt.PointingHandCursor
      }
    }
  }
}
