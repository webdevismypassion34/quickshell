import Quickshell.Io
import "."

Select {
  id: root

  property var fonts: []

  model: root.fonts
  previewFont: true

  Process {
    running: true
    command: ['fc-list', ':lang=en', 'family']

    stdout: StdioCollector {
      onStreamFinished: root.fonts = [...new Set(text.split('\n').map(line => line.split(',')[0].trim()).filter(Boolean))].sort()
    }
  }
}
