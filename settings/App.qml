pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell
import ".."
import "../components"
import "../animations"

import "global"
import "hyprland"
import "quickshell"

Loader {
  id: root

  active: false

  readonly property var sections: {
    'Global': {
      items: [
        {
          name: 'Users',
          icon: '󰀏'
        },
        {
          name: 'Theming',
          icon: '󰸌'
        },
        {
          name: 'Wallpaper',
          icon: '󰥶'
        },
        {
          name: 'Defaults',
          icon: '󱕂'
        },
      ]
    },
    'Hyprland': {
      items: [
        {
          name: 'Autostart',
          icon: '󰐥'
        },
        {
          name: 'Keybindings',
          icon: '󰥻'
        },
        {
          name: 'Monitors',
          icon: '󰍹'
        },
        {
          name: 'Windowrules',
          icon: '󱂬'
        },
        {
          name: 'Input',
          icon: '󰍿'
        },
        {
          name: 'Environment',
          icon: '󰫧'
        },
      ]
    },
    'Quickshell': {
      items: [
        {
          name: 'Status Bar',
          icon: '󰘔'
        },
        {
          name: 'App Launcher',
          icon: '󰀻'
        },
        {
          name: 'Notifications',
          icon: '󰂜'
        },
        {
          name: 'Lyric Data',
          icon: '󱝠'
        }
      ]
    }
  }
  property var selectedPage: Object.values(sections)[0].items[0].name
  property var selectedSection: Object.entries(sections)[0][0]

  function navigate(section, tab) {
    selectedSection = section
    selectedPage = tab
  }

  function open() {
    root.active = true
  }

  sourceComponent: FloatingWindow {
    id: window

    implicitWidth: 800
    implicitHeight: 500
    visible: true
    color: Theme.bg

    onVisibleChanged: {
      if (!visible)
        root.active = false
    }

    MouseArea {
      anchors.fill: parent
      onClicked: forceActiveFocus()
    }

    Row {
      anchors.fill: parent

      Rectangle {
        id: sidebar

        color: Theme.darkbg
        width: 200
        height: window.height

        Column {
          id: pageList

          anchors.horizontalCenter: parent.horizontalCenter
          anchors.verticalCenter: parent.verticalCenter
          width: parent.width - 20
          height: parent.height - 20

          Repeater {
            model: Object.entries(root.sections)

            Column {
              id: section
              width: pageList.width
              topPadding: index === 0 ? 0 : 20

              required property var modelData
              required property var index

              Item {
                height: 28
                width: pageList.width - 20
                anchors.horizontalCenter: parent.horizontalCenter

                Rectangle {
                  height: 1
                  width: parent.width
                  color: Theme.surface0
                  anchors.verticalCenter: parent.verticalCenter

                  Rectangle {
                    color: Theme.darkbg
                    width: sectionLabel.width + 8
                    height: Theme.fontSize
                    anchors.verticalCenter: parent.verticalCenter

                    Label {
                      id: sectionLabel

                      anchors.verticalCenter: parent.verticalCenter
                      text: section.modelData[0]
                      color: Theme.overlay1
                      font.pixelSize: Math.round(Theme.fontSize / 7 * 6)
                    }
                  }
                }
              }

              Repeater {
                model: section.modelData[1].items

                Rectangle {
                  id: page

                  readonly property bool selected: root.selectedPage === modelData.name

                  color: selected ? Theme.surface0 : ca.hovered ? Theme.withOpacity(Theme.surface0, 0.5) : Theme.transparent
                  width: parent.width
                  height: 35
                  radius: Theme.rounding

                  required property var modelData

                  Row {
                    id: lc

                    readonly property color textColor: page.selected ? Theme.accent : ca.hovered ? Theme.fg : Theme.subtext0

                    width: parent.width - 20
                    height: parent.height
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 10

                    Item {
                      width: 20
                      height: parent.height

                      Label {
                        text: page.modelData.icon
                        font.pixelSize: Math.round(Theme.fontSize * 9 / 7)
                        anchors.centerIn: parent
                        color: lc.textColor
                      }
                    }

                    Label {
                      text: page.modelData.name
                      color: lc.textColor
                      anchors.verticalCenter: parent.verticalCenter
                    }
                  }

                  ClickArea {
                    id: ca

                    onClicked: {
                      root.navigate(section.modelData[0], page.modelData.name)
                    }
                  }

                  Behavior on color {
                    ColorAnim {}
                  }
                }
              }
            }
          }
        }
      }

      Rectangle {
        width: 1

        color: Theme.border
        height: parent.height
      }

      Item {
        width: window.width - sidebar.width - 1
        height: parent.height

        Flickable {
          id: pageFlick

          anchors {
            fill: parent
            leftMargin: 32
            rightMargin: 32
            topMargin: 28
          }
          clip: true
          boundsBehavior: Flickable.StopAtBounds
          contentWidth: width
          contentHeight: pageLoader.item?.implicitHeight ?? 0

          Loader {
            id: pageLoader

            width: pageFlick.width
            source: `${root.selectedSection.toLowerCase()}/${root.selectedPage.replace(' ', '')}.qml`
          }

          ScrollBar.vertical: ScrollBar {}
        }
      }
    }
  }
}
