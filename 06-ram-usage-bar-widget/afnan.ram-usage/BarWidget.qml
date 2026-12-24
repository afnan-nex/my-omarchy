import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "afnan.ram-usage"
  implicitWidth: row.implicitWidth + Style.space(12)
  implicitHeight: Style.space(22)

  property int ramPercent: 0
  property string ramTooltip: "RAM usage — Click to open Activity"
  readonly property bool highUsage: ramPercent >= 80
  readonly property color barColor: highUsage ? "#ff3b30" : Commons.Color.accent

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

  Rectangle {
    anchors.fill: parent
    radius: Style.cornerRadius > 0 ? Math.min(Style.cornerRadius, Style.space(6)) : Style.space(4)
    color: mouseArea.containsMouse ? Style.hoverFillFor(Commons.Color.foreground, Commons.Color.accent, Commons.Color.urgent) : "transparent"

    Row {
      id: row
      anchors.centerIn: parent
      spacing: Style.space(6)

      Text {
        anchors.verticalCenter: parent.verticalCenter
        textFormat: Text.PlainText
        text: "\u{F035B}"
        color: root.highUsage ? root.barColor : Commons.Color.foreground
        font.family: Style.font.family
        font.pixelSize: Style.font.body
      }

      Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        width: Style.space(44)
        height: Style.space(7)
        radius: height / 2
        color: Qt.rgba(1, 1, 1, 0.14)
        border.width: 1
        border.color: root.highUsage ? Qt.rgba(1, 0.231, 0.188, 0.6) : Qt.rgba(1, 1, 1, 0.22)
        clip: true

        Rectangle {
          anchors.left: parent.left
          anchors.top: parent.top
          anchors.bottom: parent.bottom
          radius: parent.radius
          width: Math.max(0, Math.round(parent.width * Math.min(100, Math.max(0, root.ramPercent)) / 100))
          color: root.barColor

          Behavior on width {
            NumberAnimation {
              duration: Style.duration(180)
              easing.type: Easing.OutCubic
            }
          }
          Behavior on color {
            ColorAnimation {
              duration: Style.duration(180)
            }
          }
        }
      }

      Text {
        anchors.verticalCenter: parent.verticalCenter
        textFormat: Text.PlainText
        text: root.ramPercent + "%"
        color: root.highUsage ? root.barColor : Commons.Color.foreground
        font.family: Style.font.family
        font.pixelSize: Style.font.body
      }
    }

    MouseArea {
      id: mouseArea
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: root.bar.run("omarchy-launch-tui btop")
    }
  }
}
