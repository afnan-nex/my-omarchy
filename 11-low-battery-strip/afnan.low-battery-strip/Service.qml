import QtQuick
import Quickshell
import Quickshell.Services.UPower
import Quickshell.Wayland

Item {
  id: root

  property var shell: null

  readonly property int threshold: 30
  readonly property var battery: UPower.displayDevice
  readonly property int percent: (battery && battery.isPresent)
    ? Math.round(Number(battery.percentage || 0) * 100)
    : 100
  readonly property bool discharging: !!(battery && battery.isPresent && battery.state === UPowerDeviceState.Discharging)
  readonly property bool showStrip: discharging && percent <= threshold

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
        anchors.fill: parent
        color: "transparent"
        border.width: 2
        border.color: "#ff3b30"
        opacity: 0.5
      }
    }
  }
}
