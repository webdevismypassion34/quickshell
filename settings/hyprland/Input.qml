pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Controls
import "../.."
import "../../components"
import "../../theme"
import "../../animations"

Column {
  id: root

  // bro wtf does this even do dont ask me
  readonly property var keyboardMethods: fcitxProfile.text().split(/\n(?=\[)/).filter(s => s.startsWith('[Groups/0/Items/')).map(s => s.match(/Name=(.+)/)?.[1]).filter(Boolean)

  readonly property var pointerFields: [
    {
      target: Settings,
      field: 'accelProfile',
      setting: {
        label: 'Accel Profile',
        type: 'select',
        data: {
          options: ['flat', 'adaptive'],
          width: 120
        }
      }
    },
    {
      target: Settings,
      field: 'sensitivity',
      setting: {
        label: 'Sensitivity',
        type: 'slider',
        data: {
          min: -1,
          max: 1,
          step: 0.1,
          width: 100
        }
      }
    },
    {
      target: Settings,
      field: 'naturalScroll',
      setting: {
        label: 'Natural Scroll',
        type: 'toggle'
      }
    },
    {
      target: Settings,
      field: 'tapToClick',
      setting: {
        label: 'Tap to Click',
        type: 'toggle'
      }
    },
  ]

  readonly property var keyboardFields: [
    {
      target: Settings,
      field: 'keyboardMethod',
      setting: {
        label: 'Keyboard Layout',
        type: 'select',
        data: {
          options: root.keyboardMethods,
          width: 120
        }
      }
    },
  ]

  FileView {
    id: fcitxProfile
    path: `${Settings.home}/fcitx5/profile`
    blockLoading: true
  }

  function applyKeyboardMethod(method) {
    Utils.exec(['fcitx5-remote', '-s', method])
    fcitxProfile.setText(fcitxProfile.text().replace(/DefaultIM=\S*/, `DefaultIM=${method}`))
  }

  SettingsHeader {
    name: 'Input'
    applyButton: true
    onApplyClicked: {
      pointerGroup.commit()
      keyboardGroup.commit()

      Theme.applyTemplate('hyprland.lua')

      root.applyKeyboardMethod(Settings.keyboardMethod)
    }
  }

  Column {
    width: parent.width
    spacing: 8

    SettingsGroup {
      id: pointerGroup

      name: 'Pointer'
      fields: root.pointerFields
    }

    SettingsGroup {
      id: keyboardGroup

      name: 'Keyboard'
      fields: root.keyboardFields
    }
  }
}
