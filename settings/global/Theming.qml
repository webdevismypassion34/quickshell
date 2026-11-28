import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Controls
import "../.."
import "../../components"
import "../../theme"

Column {
  id: root

  readonly property var layoutFields: [
    {
      target: Theme,
      field: 'rounding',
      setting: {
        label: 'Rounding',
        type: 'slider',
        data: {
          min: 0,
          max: 15,
          units: 'px'
        }
      }
    },
    {
      target: Theme,
      field: 'power',
      setting: {
        label: 'Power',
        type: 'slider',
        data: {
          min: 1,
          max: 5
        }
      }
    },
    {
      target: Theme,
      field: 'outsideMargin',
      setting: {
        label: 'Margin',
        type: 'slider',
        data: {
          min: 0,
          max: 10,
          units: 'px'
        }
      }
    },
  ]

  readonly property var motionFields: [
    {
      target: Settings,
      field: 'animationsEnabled',
      setting: {
        label: 'Animations',
        type: 'toggle'
      }
    },
    {
      target: Settings,
      field: 'animDuration',
      setting: {
        label: 'Duration',
        type: 'slider',
        data: {
          min: 0,
          max: 1000,
          units: 'ms'
        }
      }
    },
  ]

  SettingsHeader {
    name: 'Theming'
    applyButton: true
    onApplyClicked: {
      const selectedScheme = schemeSelect.displayText.replace(' ', '')

      // qmllint disable eval
      if (/^[a-zA-Z]+$/.test(selectedScheme) && Theme.selectedTheme.name !== selectedScheme)
        Theme.selectedTheme = eval(selectedScheme)
      // qmllint enable eval

      Theme.accent = Theme.selectedTheme[accentSelect.displayText.toLowerCase()]

      layoutGroup.commit()
      motionGroup.commit()

      Theme.changeGlobalTheme()
    }
  }

  Column {
    width: parent.width
    spacing: 8

    SettingsGroup {
      id: colorsGroup

      name: 'Colors'

      property var colorSchemes: []

      Process {
        id: colorSchemeProc

        running: true
        command: ['ls', 'theme']
        workingDirectory: Settings.configDir

        stdout: StdioCollector {
          onStreamFinished: colorsGroup.colorSchemes = this.text.split('\n').filter(v => v.includes('.qml')).map(v => v.split('.')[0])
        }
      }

      Item {
        width: parent.width
        height: 52

        Label {
          anchors.left: parent.left
          anchors.verticalCenter: parent.verticalCenter
          text: 'Color Scheme'
        }

        Select {
          id: schemeSelect

          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          width: 200
          options: colorsGroup.colorSchemes.map(v => v.replace(/[a-z][A-Z]/, v => v[0] + ' ' + v[1]))
          currentIndex: colorsGroup.colorSchemes.findIndex(v => v === Theme.selectedTheme.name)
        }
      }

      Item {
        width: parent.width
        height: 52

        Label {
          anchors.left: parent.left
          anchors.verticalCenter: parent.verticalCenter
          text: 'Accent Color'
        }

        Select {
          id: accentSelect

          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          width: 200
          options: ['Red', 'Orange', 'Yellow', 'Green', 'Teal', 'Blue', 'Purple',]
          currentIndex: options.findIndex(v => v.toLowerCase() === Settings.persistent.currentAccent)
        }
      }
    }

    SettingsGroup {
      id: layoutGroup

      name: 'Layout'
      fields: root.layoutFields
    }

    SettingsGroup {
      id: motionGroup

      name: 'Motion'
      fields: root.motionFields
    }
  }
}
