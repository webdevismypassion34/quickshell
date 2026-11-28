import QtQuick
import ".."

Row {
  id: root

  height: Theme.fontSize * 2

  spacing: 12

  property real value: min
  property real min: 0
  property real max: 100
  property real step: 1
  property int trackWidth: 100
  property string units: ''
  signal moved

  readonly property int places: String(step).split('.')[1]?.length ?? 0

  Item {
    id: slider

    anchors.verticalCenter: parent.verticalCenter

    height: 14
    width: root.trackWidth

    Rectangle {
      color: Theme.surface0
      width: slider.width
      height: 4
      anchors.verticalCenter: parent.verticalCenter
      radius: Infinity
    }

    Rectangle {
      id: filled
      color: Theme.accent
      width: slider.width * (root.value - root.min) / (root.max - root.min)
      height: 4
      radius: Infinity
      anchors.verticalCenter: parent.verticalCenter
    }

    Rectangle {
      width: slider.height
      height: width
      radius: Infinity
      color: Theme.fg
      x: filled.width - width / 2
    }

    MouseArea {
      anchors.fill: parent
      preventStealing: true

      function update(x) {
        const places = Number.isInteger(root.step) ? 0 : root.step.toString().split('.')[1].length
        const r = Math.max(0, Math.min(1, x / slider.width))
        let v = root.min + r * (root.max - root.min)
        if (root.step > 0)
          v = +(root.min + Math.round((v - root.min) / root.step) * root.step).toFixed(places)
        let oldValue = root.value
        root.value = Math.min(root.max, v)
        if (oldValue !== root.value)
          root.moved()
      }

      onPressed: e => update(e.x)
      onPositionChanged: e => {
        if (pressed)
          update(e.x)
      }
    }
  }

  Label {
    text: root.value.toFixed(root.places) + (root.units ? ' ' + root.units : '')
    anchors.verticalCenter: parent.verticalCenter
    horizontalAlignment: Text.AlignRight
    width: 48
  }
}
