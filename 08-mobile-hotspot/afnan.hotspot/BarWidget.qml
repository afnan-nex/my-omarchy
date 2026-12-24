import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "afnan.hotspot"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  property bool popupOpen: false
  property bool busy: false
  property bool hotspotActive: false
  property string ssid: ""
  property string password: ""
  property string band: "auto"
  property string iface: ""
  property string ip: ""
  property var clients: []
  property var qrRows: []
  property string errorText: ""

  property bool showPassword: false
  property bool showQr: false

  readonly property string ctlPath: Qt.resolvedUrl("hotspot-ctl").toString().replace(/^file:\/\//, "")

  function close() {
    popupOpen = false
  }

  function generatePassword() {
    var chars = "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789"
    var out = ""
    for (var i = 0; i < 10; i++) {
      out += chars.charAt(Math.floor(Math.random() * chars.length))
    }
    pwField.text = out
  }

  function applyStatus(jsonText) {
    try {
      var data = JSON.parse(jsonText)
      root.hotspotActive = !!data.active
      root.ssid = String(data.ssid || "")
      root.password = String(data.password || "")
      root.band = String(data.band || "auto")
      root.iface = String(data.iface || "")
      root.ip = String(data.ip || "")
      root.clients = Array.isArray(data.clients) ? data.clients : []
      root.qrRows = Array.isArray(data.qr) ? data.qr : []
      root.errorText = String(data.error || "")

      if (!ssidField.activeFocus) ssidField.text = root.ssid
      if (!pwField.activeFocus) pwField.text = root.password
      if (root.showQr) qrCanvas.requestPaint()
    } catch (e) {}
  }

  function runCtl(args) {
    if (ctlProc.running) return
    root.busy = true
    ctlProc.command = [root.ctlPath].concat(args)
    ctlProc.running = true
  }

  Process {
    id: ctlProc
    stdout: StdioCollector {
      onStreamFinished: root.applyStatus(this.text)
    }
    onExited: root.busy = false
  }

  Timer {
    interval: 5000
    running: root.popupOpen || root.hotspotActive
    repeat: true
    onTriggered: if (!ctlProc.running) root.runCtl(["status"])
  }

  Component.onCompleted: runCtl(["status"])

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "\u{F0003}"
    active: root.hotspotActive
    tooltipText: root.hotspotActive
      ? ("Hotspot: " + root.ssid + " (" + root.clients.length + " connected)")
      : "Mobile Hotspot (Off)"
    onPressed: function(mouseButton) {
      if (mouseButton === Qt.RightButton) {
        root.runCtl([root.hotspotActive ? "stop" : "start"])
      } else {
        root.popupOpen = !root.popupOpen
        if (root.popupOpen) root.runCtl(["status"])
      }
    }
  }

  PanelWindow {
    id: popup
    readonly property var anchorWin: root.QsWindow ? root.QsWindow.window : null
    screen: anchorWin ? anchorWin.screen : null

    visible: root.popupOpen || card.opacity > 0
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "omarchy-hotspot-card"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: root.popupOpen ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    mask: Region { item: root.popupOpen ? card : null }

    anchors {
      top: root.bar ? root.bar.position !== "bottom" : true
      bottom: root.bar ? root.bar.position === "bottom" : false
      right: root.bar ? root.bar.position !== "left" : true
      left: root.bar ? root.bar.position === "left" : false
    }

    margins {
      top: (root.bar && root.bar.position === "top") ? (root.barSize + Style.gapsOut) : Style.gapsOut
      bottom: (root.bar && root.bar.position === "bottom") ? (root.barSize + Style.gapsOut) : Style.gapsOut
      left: (root.bar && root.bar.position === "left") ? (root.barSize + Style.gapsOut) : Style.gapsOut
      right: (root.bar && root.bar.position === "right") ? (root.barSize + Style.gapsOut) : Style.gapsOut
    }

    implicitWidth: Style.space(334)
    implicitHeight: contentCol.implicitHeight + Style.spacing.popupPadding * 2 + Style.space(8)

    onVisibleChanged: {
      if (!root.bar) return
      if (root.popupOpen) root.bar.requestPopout(root)
      else if (root.bar.activePopout === root) root.bar.releasePopout(root)
    }

    HyprlandFocusGrab {
      active: root.popupOpen
      windows: popup.anchorWin ? [popup, popup.anchorWin] : [popup]
      onCleared: root.close()
    }

    BorderSurface {
      id: card
      anchors.fill: parent
      color: Commons.Color.popups.background
      borderSpec: Border.localOrSurfaceSpec("popups", "border", Commons.Color.popups.border, Commons.Color.popups.border, Math.max(1, Style.space(2)))
      padding: Style.spacing.popupPadding
      radius: Style.cornerRadius

      property real shown: root.popupOpen ? 1 : 0
      Behavior on shown {
        id: showing
        NumberAnimation {
          duration: Style.duration(showing.targetValue > 0 ? 180 : 120)
          easing.type: Easing.Bezier
          easing.bezierCurve: Style.easeOut
        }
      }
      opacity: shown
      scale: 0.97 + 0.03 * shown

      FocusScope {
        anchors.fill: parent
        anchors.topMargin: card.contentTopInset
        anchors.rightMargin: card.contentRightInset
        anchors.bottomMargin: card.contentBottomInset
        anchors.leftMargin: card.contentLeftInset
        focus: root.popupOpen
        Keys.onEscapePressed: root.close()

        Column {
          id: contentCol
          width: parent.width
          spacing: Style.space(10)

          // Header + On/Off toggle
          RowLayout {
            width: parent.width
            spacing: Style.space(8)

            Column {
              Layout.fillWidth: true
              spacing: Style.space(2)

              Text {
                textFormat: Text.PlainText
                text: "Mobile Hotspot"
                color: Commons.Color.popups.text
                font.family: Style.font.family
                font.pixelSize: Style.font.subtitle
                font.bold: true
              }

              Text {
                textFormat: Text.PlainText
                text: root.hotspotActive
                  ? ("Active" + (root.ip ? " · " + root.ip : "") + " · " + root.clients.length + " connected")
                  : ("Off" + (root.iface ? " · " + root.iface : ""))
                color: root.hotspotActive ? Commons.Color.accent : Util.alpha(Commons.Color.popups.text, 0.65)
                font.family: Style.font.family
                font.pixelSize: Style.font.caption
              }
            }

            ToggleSwitch {
              checked: root.hotspotActive
              busy: root.busy
              onToggled: root.runCtl([root.hotspotActive ? "stop" : "start"])
            }
          }

          // Connected devices list (when active)
          Column {
            width: parent.width
            spacing: Style.space(4)
            visible: root.hotspotActive && root.clients.length > 0

            PanelSeparator { width: parent.width }

            Text {
              textFormat: Text.PlainText
              text: "Connected devices"
              color: Util.alpha(Commons.Color.popups.text, 0.7)
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
            }

            Repeater {
              model: root.clients
              delegate: Text {
                required property var modelData
                width: contentCol.width
                elide: Text.ElideRight
                textFormat: Text.PlainText
                text: "• " + (modelData.name || modelData.mac) + (modelData.ip && modelData.name !== modelData.ip ? " (" + modelData.ip + ")" : "")
                color: Commons.Color.popups.text
                font.family: Style.font.family
                font.pixelSize: Style.font.caption
              }
            }
          }

          PanelSeparator { width: parent.width }

          // Network Name (SSID)
          Column {
            width: parent.width
            spacing: Style.space(4)

            Text {
              textFormat: Text.PlainText
              text: "Network name"
              color: Util.alpha(Commons.Color.popups.text, 0.75)
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
            }

            TextField {
              id: ssidField
              width: parent.width
              text: root.ssid
              placeholderText: "Hotspot name"
              foreground: Commons.Color.popups.text
              accent: Commons.Color.accent
              Keys.onReturnPressed: root.runCtl(["save", ssidField.text, pwField.text, root.band])
            }
          }

          // Password
          Column {
            width: parent.width
            spacing: Style.space(4)

            Text {
              textFormat: Text.PlainText
              text: "Password (min 8 chars)"
              color: Util.alpha(Commons.Color.popups.text, 0.75)
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
            }

            RowLayout {
              width: parent.width
              spacing: Style.space(6)

              TextField {
                id: pwField
                Layout.fillWidth: true
                text: root.password
                password: true
                revealed: root.showPassword
                font.letterSpacing: 0
                placeholderText: "Password"
                foreground: Commons.Color.popups.text
                accent: Commons.Color.accent
                Keys.onReturnPressed: root.runCtl(["save", ssidField.text, pwField.text, root.band])
              }

              Button {
                text: root.showPassword ? "Hide" : "Show"
                bordered: true
                foreground: Commons.Color.popups.text
                accent: Commons.Color.accent
                onClicked: root.showPassword = !root.showPassword
              }

              Button {
                text: "↻"
                tooltipText: "Generate random password"
                bordered: true
                foreground: Commons.Color.popups.text
                accent: Commons.Color.accent
                onClicked: root.generatePassword()
              }
            }
          }

          // Band selection (Auto / 2.4 GHz / 5 GHz)
          Column {
            width: parent.width
            spacing: Style.space(4)

            Text {
              textFormat: Text.PlainText
              text: "Network band"
              color: Util.alpha(Commons.Color.popups.text, 0.75)
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
            }

            RowLayout {
              width: parent.width
              spacing: Style.space(6)

              Button {
                Layout.fillWidth: true
                text: "Auto"
                bordered: true
                selected: root.band === "auto"
                foreground: Commons.Color.popups.text
                accent: Commons.Color.accent
                onClicked: root.band = "auto"
              }
              Button {
                Layout.fillWidth: true
                text: "2.4 GHz"
                bordered: true
                selected: root.band === "bg"
                foreground: Commons.Color.popups.text
                accent: Commons.Color.accent
                onClicked: root.band = "bg"
              }
              Button {
                Layout.fillWidth: true
                text: "5 GHz"
                bordered: true
                selected: root.band === "a"
                foreground: Commons.Color.popups.text
                accent: Commons.Color.accent
                onClicked: root.band = "a"
              }
            }
          }

          // Actions: Save + QR Toggle
          RowLayout {
            width: parent.width
            spacing: Style.space(6)

            Button {
              Layout.fillWidth: true
              text: root.busy ? "Working..." : "Save settings"
              bordered: true
              active: true
              foreground: Commons.Color.popups.text
              accent: Commons.Color.accent
              onClicked: root.runCtl(["save", ssidField.text, pwField.text, root.band])
            }

            Button {
              text: root.showQr ? "Hide QR" : "QR Code"
              bordered: true
              selected: root.showQr
              foreground: Commons.Color.popups.text
              accent: Commons.Color.accent
              onClicked: {
                root.showQr = !root.showQr
                if (root.showQr) qrCanvas.requestPaint()
              }
            }
          }

          // QR Code display
          Rectangle {
            visible: root.showQr && root.qrRows.length > 0
            anchors.horizontalCenter: parent.horizontalCenter
            width: Style.space(164)
            height: Style.space(164)
            radius: Style.space(8)
            color: "white"

            Canvas {
              id: qrCanvas
              anchors.centerIn: parent
              width: Style.space(144)
              height: Style.space(144)
              onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                var rows = root.qrRows
                if (!rows || rows.length === 0) return
                var n = rows.length
                var cell = width / n
                ctx.fillStyle = "#111111"
                for (var r = 0; r < n; r++) {
                  var line = rows[r]
                  for (var c = 0; c < line.length; c++) {
                    if (line.charAt(c) === "1") {
                      ctx.fillRect(Math.floor(c * cell), Math.floor(r * cell), Math.ceil(cell), Math.ceil(cell))
                    }
                  }
                }
              }
            }
          }

          // Error message (if any)
          Text {
            visible: root.errorText !== ""
            width: parent.width
            wrapMode: Text.WordWrap
            textFormat: Text.PlainText
            text: root.errorText
            color: Commons.Color.urgent
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
          }
        }
      }
    }
  }
}
