import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "afnan.ram-usage"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  property int ramPercent: 0
  property string ramTooltip: "RAM usage — Click to open Activity"

  function updateFromMeminfo(content) {
    if (!content) return
    var totalKb = 0
    var availKb = 0
    var lines = content.split("\n")
    for (var i = 0; i < lines.length; i++) {
      var line = lines[i]
      if (line.indexOf("MemTotal:") === 0) {
        totalKb = parseInt(line.replace(/[^0-9]/g, ""), 10) || 0
      } else if (line.indexOf("MemAvailable:") === 0) {
        availKb = parseInt(line.replace(/[^0-9]/g, ""), 10) || 0
      }
      if (totalKb > 0 && availKb > 0) break
    }
    if (totalKb <= 0) return

    var usedKb = Math.max(0, totalKb - availKb)
    var pct = Math.round((usedKb / totalKb) * 100)
    var usedGb = (usedKb / 1048576).toFixed(1)
    var totalGb = (totalKb / 1048576).toFixed(1)
    root.ramPercent = pct
    root.ramTooltip = "RAM: " + usedGb + " / " + totalGb + " GB (" + pct + "%) — Click to open Activity"
  }

  FileView {
    id: meminfoFile
    path: "/proc/meminfo"
    blockLoading: true
    onLoaded: root.updateFromMeminfo(meminfoFile.text())
  }

  Timer {
    interval: 3000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: meminfoFile.reload()
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "\u{F035B} " + root.ramPercent + "%"
    active: root.ramPercent >= 85
    tooltipText: root.ramTooltip
    onPressed: function(mouseButton) {
      if (mouseButton === Qt.LeftButton) {
        root.bar.run("omarchy-launch-tui btop")
      }
    }
  }
}
