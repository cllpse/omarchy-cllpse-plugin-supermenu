import QtQuick
import Quickshell.Hyprland
import Quickshell.Io
import qs.Commons

// Kept in both plugins so either can be installed on its own.
Item {
  id: root
  readonly property real power: options["decoration:rounding_power"] ?? 2
  readonly property real windowRadius: (options["decoration:rounding"] ?? Style.cornerRadius) * power / 2
  readonly property real outlineRadius: windowRadius > 0
    ? windowRadius + (options["general:border_size"] ?? 0) : 0
  property var options: ({})
  property bool refreshPending: false

  Process {
    id: reader
    running: true
    command: ["hyprctl", "-j", "--batch",
      "getoption decoration:rounding ; getoption decoration:rounding_power ; getoption general:border_size"]
    stdout: StdioCollector {
      onStreamFinished: {
        const values = {}
        for (const block of text.trim().split(/\n\s*\n/)) {
          try {
            const option = JSON.parse(block)
            const value = option.float ?? option.int
            if (Number.isFinite(value) && value >= 0 &&
                (option.option !== "decoration:rounding_power" || value >= 1))
              values[option.option] = value
          } catch (error) {
            // Older Hyprland versions may not expose every option.
          }
        }
        if (Object.keys(values).length > 0) root.options = values
      }
    }
    onExited: {
      if (!root.refreshPending) return
      root.refreshPending = false
      Qt.callLater(root.refresh)
    }
  }

  function refresh() {
    if (reader.running) refreshPending = true
    else reader.running = true
  }

  Connections {
    target: Hyprland
    function onRawEvent(event) {
      if (event.name === "configreloaded") root.refresh()
    }
  }
}
