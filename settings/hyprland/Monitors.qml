pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Widgets
import QtQuick
import QtQuick.Controls
import "../.."
import "../../components"
import "../../theme"
import "../../animations"

Column {
  id: root

  readonly property var monitors: Hyprland.monitors
  property int totalWidth: 0
  property int totalHeight: 0

  property string selected: ''
  property bool monitorEnabled: true
  property string monitorMode: ''

  property var selectedMonitor: null

  readonly property string infoName: root.selectedMonitor?.name ?? ''
  readonly property string infoDescription: root.selectedMonitor?.lastIpcObject.description ?? ''
  readonly property string infoScale: root.selectedMonitor ? `${root.selectedMonitor.scale}` : ''
  readonly property string infoVrr: root.selectedMonitor ? `${root.selectedMonitor.lastIpcObject.vrr}` : ''
  readonly property string infoTearing: root.selectedMonitor ? `${root.selectedMonitor.lastIpcObject.activelyTearing}` : ''

  readonly property var infoFields: [
    {
      target: root,
      field: 'infoName',
      setting: {
        label: 'Selected',
        type: 'info'
      }
    },
    {
      target: root,
      field: 'infoDescription',
      setting: {
        label: 'Description',
        type: 'info'
      }
    },
    {
      target: root,
      field: 'infoScale',
      setting: {
        label: 'Scale',
        type: 'info'
      }
    },
    {
      target: root,
      field: 'infoVrr',
      setting: {
        label: 'VRR',
        type: 'info'
      }
    },
    {
      target: root,
      field: 'infoTearing',
      setting: {
        label: 'Tearing',
        type: 'info'
      }
    },
  ]

  property var availableModes: []

  readonly property var enabledFields: [
    {
      target: root,
      field: 'monitorEnabled',
      setting: {
        label: 'Enabled',
        type: 'toggle'
      }
    },
  ]

  function syncMonitorFields() {
    root.selectedMonitor = root.monitors.values.filter(m => m.name === root.selected)[0] ?? root.monitors.values.filter(m => m.focused)[0] ?? root.monitors.values[0]

    if (!root.selectedMonitor)
      return
    root.availableModes = [...new Set(root.selectedMonitor.lastIpcObject.availableModes.map(m => m.replace(/([\d.]+)Hz$/, (_, h) => `${Math.round(+h)}Hz`)))]

    const saved = Settings.persistent.monitors?.[root.selectedMonitor.name]
    root.monitorEnabled = saved ? saved.enabled : !root.selectedMonitor.lastIpcObject.disabled
    root.monitorMode = saved ? saved.mode : `${root.selectedMonitor.width}x${root.selectedMonitor.height}@${Math.round(root.selectedMonitor.lastIpcObject.refreshRate)}Hz`
  }

  function applyMonitorSettings() {
    const m = root.selectedMonitor
    if (!m)
      return
    Settings.persistent.monitors = Object.assign({}, Settings.persistent.monitors ?? {}, {
      [m.name]: {
        enabled: root.monitorEnabled,
        mode: root.monitorMode
      }
    })

    Settings.monitorsBlock = Settings.buildMonitorsBlock(Settings.persistent.monitors)

    Theme.applyTemplate('monitors.lua')
  }

  onSelectedChanged: root.syncMonitorFields()

  Component.onCompleted: {
    const boundRight = monitors.values.reduce((max, monitor) => Math.max(max, monitor.x + monitor.width / monitor.scale), 0)
    const boundLeft = monitors.values.reduce((min, monitor) => Math.min(min, monitor.x), 0)

    const boundBottom = monitors.values.reduce((max, monitor) => Math.max(max, monitor.y + monitor.height / monitor.scale), 0)
    const boundTop = monitors.values.reduce((min, monitor) => Math.min(min, monitor.y), 0)

    totalWidth = boundRight - boundLeft
    totalHeight = boundBottom - boundTop

    root.selected = monitors.values.filter(m => m.focused)[0]?.name ?? monitors.values[0]?.name ?? ''
    root.syncMonitorFields()
  }

  SettingsHeader {
    name: 'Monitors'
    applyButton: true
    onApplyClicked: {
      monitorGroup.commit()
      modeField.commit()
      root.applyMonitorSettings()
    }
  }

  // @TODO make preview draggable/resizable
  Item {
    id: monitorDisplay

    readonly property int smaller: 10
    readonly property real fitScale: Math.min((root.width - 5) / (root.totalWidth / smaller), 2000 / (root.totalHeight / smaller), 1)
    width: root.totalWidth / smaller * fitScale
    height: root.totalHeight / smaller * fitScale

    Repeater {
      model: root.monitors

      Rectangle {
        required property var modelData

        x: modelData.x / monitorDisplay.smaller * monitorDisplay.fitScale
        y: modelData.y / monitorDisplay.smaller * monitorDisplay.fitScale
        width: modelData.width / modelData.scale / monitorDisplay.smaller * monitorDisplay.fitScale
        height: modelData.height / modelData.scale / monitorDisplay.smaller * monitorDisplay.fitScale

        color: Theme.surface0 // @TODO make it show monitor content (blurred?)
        radius: Theme.rounding
        border.width: 1
        border.color: root.selected === modelData.name ? Theme.accent : Theme.border

        Label {
          anchors.centerIn: parent
          horizontalAlignment: Text.AlignHCenter
          renderType: Text.QtRendering
          text: `${parent.modelData.name}\n${parent.modelData.width} x ${parent.modelData.height}\n${Math.round(parent.modelData.lastIpcObject.refreshRate)}hz`
        }

        ClickArea {
          onClicked: root.selected = parent.modelData.name
        }

        Behavior on border.color {
          ColorAnim {}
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

  SettingsGroup {
    name: 'Info'
    fields: root.infoFields
  }

  SettingsGroup {
    id: monitorGroup

    name: 'Selected Monitor'
    fields: root.enabledFields

    SettingsField {
      id: modeField

      width: parent.width
      height: 52

      target: root
      field: 'monitorMode'
      // @TODO add individual res/refresh
      setting: ({
          label: 'Mode',
          type: 'select',
          data: {
            options: root.availableModes
          }
        })
    }
  }
}
