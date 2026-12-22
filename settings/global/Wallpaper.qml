pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import QtQuick
import QtQuick.Controls
import Qt.labs.folderlistmodel
import "../.."
import "../../components"
import "../../theme"
import "../../animations"

Column {
  id: root

  property string selected: ''
  property var wallpapers: []
  property string backend: 'awww' // @TODO add more options, wire up hyprpaper

  readonly property int gridSpacing: 4
  readonly property real tileWidth: (root.width - root.gridSpacing * 3) / 4
  readonly property real tileHeight: root.tileWidth * 9 / 16

  readonly property var filteredWallpapers: root.wallpapers.filter(item => item && (item.includes('.png') || item.includes('.jp')))

  readonly property var sourceFields: [
    {
      target: root,
      field: 'backend',
      setting: {
        label: 'Backend',
        type: 'select',
        data: {
          options: ['awww', 'hyprpaper']
        }
      }
    },
    {
      target: Settings,
      field: 'wallpaperDir',
      setting: {
        label: 'Folder',
        type: 'dir'
      }
    },
  ]

  Component.onCompleted: {
    Utils.exec(['awww', 'query', '--json'], stdout => {
      root.selected = JSON.parse(stdout)[''][0].displaying.image
    })
  }

  FolderListModel {
    id: wallpaperModel

    folder: 'file://' + Settings.wallpaperDir
    showDirs: false
    sortField: FolderListModel.Name

    onStatusChanged: if (status === FolderListModel.Ready)
      root.wallpapers = Array.from({
        length: count
      }, (_, i) => get(i, 'fileName'))
  }

  SettingsHeader {
    name: 'Wallpaper'
    applyButton: true
    onApplyClicked: sourceGroup.commit()
  }

  SettingsGroup {
    id: sourceGroup

    name: 'Source'
    fields: root.sourceFields
  }

  SettingsHeader {
    name: 'Current'
    group: true
  }

  ClippingRectangle {
    id: wallpaper

    readonly property int maxHeight: 300
    readonly property real aspectRatio: image.status === Image.Ready ? image.implicitHeight / image.implicitWidth : 9 / 16

    color: Theme.bg
    width: Math.min(parent.width, wallpaper.maxHeight / wallpaper.aspectRatio)
    height: width * wallpaper.aspectRatio
    x: (parent.width - width) / 2
    radius: Theme.rounding

    border {
      width: 1
      color: Theme.border
    }

    Image {
      id: image

      anchors.fill: parent
      source: root.selected
      fillMode: Image.PreserveAspectFit
      smooth: true
      mipmap: true
      asynchronous: true
    }
  }

  Label {
    text: root.selected.split('/').pop()
    anchors.horizontalCenter: parent.horizontalCenter
  }

  // ez bottom margin
  Rectangle {
    color: Theme.transparent
    height: 10
    width: 1
  }

  SettingsHeader {
    name: 'Wallpapers'
    group: true
  }

  Grid {
    width: parent.width
    columns: 4
    spacing: root.gridSpacing

    Repeater {
      model: root.filteredWallpapers

      ClippingRectangle {
        id: wallpaperSmall

        required property string modelData

        color: Theme.bg
        width: root.tileWidth
        height: root.tileHeight
        radius: Theme.rounding

        border {
          width: 1
          color: wallpaperSelect.hovered ? Theme.accent : Theme.border

          Behavior on color {
            ColorAnim {}
          }
        }

        Image {
          anchors.fill: parent
          source: Settings.wallpaperDir + '/' + wallpaperSmall.modelData
          smooth: true
          mipmap: true
          asynchronous: true
          sourceSize: Qt.size(wallpaperSmall.width, wallpaperSmall.height)
        }

        Rectangle {
          opacity: wallpaperSelect.hovered ? 1 : 0
          width: label.width + 10
          height: label.height + 10
          color: Theme.darkbg
          radius: Theme.rounding
          anchors.horizontalCenter: parent.horizontalCenter
          anchors.verticalCenter: parent.verticalCenter

          Behavior on opacity {
            NumberAnim {}
          }

          Label {
            id: label

            text: wallpaperSmall.modelData
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
          }
        }

        ClickArea {
          id: wallpaperSelect
          onClicked: () => {
            Utils.exec(['awww', 'img', Settings.wallpaperDir + '/' + wallpaperSmall.modelData])
            root.selected = Settings.wallpaperDir + '/' + wallpaperSmall.modelData
          }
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
