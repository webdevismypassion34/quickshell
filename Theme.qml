// this file is for all the VISUAL properties - colors, sizes, font, animation, etc..

pragma Singleton

// qmllint disable unused-imports eval

import Quickshell
import Quickshell.Io
import QtQuick
import "theme" // would say unused import because it's used via `eval`
import "."

Singleton {
  id: root

  // this is safe because unless the user manually modifies persistent.json, it can't have anything bad
  property var selectedTheme: eval(Settings.persistent.currentTheme)

  // colors
  readonly property color darkbg: selectedTheme.mantle
  readonly property color bg: selectedTheme.base
  readonly property color fg: selectedTheme.text
  readonly property color border: selectedTheme.crust
  readonly property color surface0: selectedTheme.surface0
  readonly property color surface1: selectedTheme.surface1
  readonly property color surface2: selectedTheme.surface2
  readonly property color overlay0: selectedTheme.overlay0
  readonly property color overlay1: selectedTheme.overlay1
  readonly property color overlay2: selectedTheme.overlay2
  readonly property color subtext0: selectedTheme.subtext0
  readonly property color subtext1: selectedTheme.subtext1
  readonly property color purple: selectedTheme.purple
  readonly property color red: selectedTheme.red
  readonly property color orange: selectedTheme.orange
  readonly property color yellow: selectedTheme.yellow
  readonly property color green: selectedTheme.green
  readonly property color blue: selectedTheme.blue

  property color accent: selectedTheme[Settings.persistent.currentAccent]

  // colors - do not change these
  readonly property color transparent: '#00000000'
  readonly property color arch: "#1793d1"

  // pixel measurements (excluding font)
  property int barHeight: 50
  property int outsideMargin: Settings.persistent.outsideMargin
  property int rounding: Settings.persistent.rounding
  readonly property int notificationWidth: 350
  readonly property int notificationHeight: 60
  readonly property int notificationInnerMargin: 10

  // font
  property string fontFamily: Settings.persistent.fontFamily ?? "JetBrainsMono Nerd Font Propo"
  property int fontType: Settings.persistent.fontType ?? Font.Bold
  property int fontSize: Settings.persistent.fontSize ?? 14

  // animations
  readonly property int animDuration: Settings.animationsEnabled ? Settings.animDuration : 0
  readonly property int easingType: Easing.OutQuint

  // functions
  function withOpacity(color, alpha) {
    return Qt.rgba(color.r, color.g, color.b, alpha)
  }

  // only for templates
  readonly property int insideMargin: Math.round(outsideMargin / 2)
  property int power: 2

  FileView {
    id: targetsFile
    path: `${Settings.configDir}/templates/target.json`
    blockLoading: true
    watchChanges: true
    onFileChanged: reload()
  }

  FileView {
    id: writeFile
    blockLoading: true
  }

  function applyTarget(t, onDone) {
    const {
      template,
      target,
      posthook
    } = t

    Utils.exec({
      command: ['cat', template],
      workingDirectory: Settings.configDir + '/templates'
    }, stdout => {
      const content = stdout.replace(/\$\{([\w:]+)\}|\$(\w+)/g, (match, braced, bare) => {
        let name = braced ?? bare
        let flags = []
        if (name.includes(':'))
          [name, ...flags] = name.split(':')

        let value = root[name] ?? selectedTheme[name] ?? Settings[name] ?? null
        if (value === null)
          return match

        if (flags.includes('nohash'))
          value = String(value).replace('#', '')

        return value
      })
      const targetFile = target.replace('%C', Settings.home)

      Utils.exec({
        command: ['sh', '-c', `mkdir -p "$(dirname '${targetFile}')" && printf '%s' '${content.replace(/'/g, "'\\''")}' > '${targetFile}' && ${posthook}`]
      }, onDone ?? (() => {}))
    })
  }

  function applyTargetsSequential(targets) {
    if (!targets.length)
      return

    const [first, ...rest] = targets
    root.applyTarget(first, () => root.applyTargetsSequential(rest))
  }

  // regenerate only the target(s) built from one template, e.g. 'hyprland.lua' - leaves everything else (kitty, discord, librewolf...) untouched
  function applyTemplate(templateName) {
    root.applyTargetsSequential(JSON.parse(targetsFile.text()).targets.filter(t => t.template === templateName))
  }

  function changeGlobalTheme(theme) {
    Settings.persistent.currentTheme = selectedTheme.name
    Settings.persistent.currentAccent = ['red', 'orange', 'yellow', 'green', 'teal', 'blue', 'purple',].find(v => selectedTheme[v] === Theme.accent)
    Settings.persistent.rounding = root.rounding
    Settings.persistent.outsideMargin = root.outsideMargin
    Settings.persistent.fontFamily = root.fontFamily
    Settings.persistent.fontSize = root.fontSize
    Settings.persistent.fontType = root.fontType

    root.applyTargetsSequential(JSON.parse(targetsFile.text()).targets)
  }
}
