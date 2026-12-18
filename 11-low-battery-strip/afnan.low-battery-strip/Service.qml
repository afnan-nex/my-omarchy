import QtQuick
import Quickshell
import Quickshell.Services.UPower
import Quickshell.Wayland
import qs.Commons

Item {
  id: root

  property var shell: null

  readonly property int threshold: 30
  readonly property int pulseThreshold: 20
  readonly property int criticalThreshold: 10
  readonly property var battery: UPower.displayDevice
  readonly property int percent: (battery && battery.isPresent)
    ? Math.round(Number(battery.percentage || 0) * 100)
    : 100
  readonly property bool discharging: !!(battery && battery.isPresent && battery.state === UPowerDeviceState.Discharging)
  readonly property bool showStrip: discharging && percent <= threshold
  readonly property bool pulsing: showStrip && percent <= pulseThreshold
  readonly property bool critical: showStrip && percent <= criticalThreshold

  Variants {
    model: Quickshell.screens

    PanelWindow {
      required property var modelData

      screen: modelData
      visible: root.showStrip
      anchors.top: true
      anchors.bottom: true
      anchors.left: true
      anchors.right: true
      color: "transparent"
      exclusionMode: ExclusionMode.Ignore
      WlrLayershell.namespace: "omarchy-low-battery-strip"
      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
      mask: Region {}

      Rectangle {
        id: borderRect
        anchors.fill: parent
        color: "transparent"
        border.width: 2
        border.color: "#ff3b30"
        opacity: 0.5

        readonly property int pulseMs: Style.duration(root.critical ? 500 : 1400)

        SequentialAnimation on opacity {
          running: root.pulsing && borderRect.pulseMs > 0
          loops: Animation.Infinite
          onRunningChanged: if (!running) borderRect.opacity = 0.5

          NumberAnimation {
            from: 0.15
            to: 0.65
            duration: borderRect.pulseMs
            easing.type: Easing.InOutSine
          }
          NumberAnimation {
            from: 0.65
            to: 0.15
            duration: borderRect.pulseMs
            easing.type: Easing.InOutSine
          }
        }
      }
    }
  }
}
