# 08 - Notification Close Button (Dismiss on Click)

## Problem
In default Omarchy / Quickshell notifications:
- There is **no visible close button** on the popup cards.
- Left-clicking anywhere on the notification triggers the default action (which opens or focuses the sending app).
- Hiding/dismissing a notification without opening the application required an obscure right-click gesture that was completely undocumented in the UI.

## Solution
We customize the notification card component (`NotificationCard.qml`) via Omarchy's official plugin cloning mechanism (`omarchy plugin clone omarchy.notifications` -> `<username>.notifications`):
- Adds a visible **✕ Close Button** to the top-right of every notification card (vertically centered on single-line toasts).
- Styled with hover background highlighting and a pointing-hand cursor.
- Intercepts clicks directly with `root.closeRequested()`, dismissing the notification immediately without activating the application.
- Keeps regular card clicks working as normal when clicking the notification body.

---

## ⚡ Quick Shortcut (One-Command)

Run from the repository root:
```bash
./08-notification-close-button/apply.sh
```

To revert to Omarchy's default notification component:
```bash
./08-notification-close-button/revert.sh
```

---

## 🛠️ Manual Instructions

1. Clone the built-in notification service plugin into your personal config:
   ```bash
   omarchy plugin clone omarchy.notifications
   ```

2. Copy `components/NotificationCard.qml` from this directory into your cloned plugin:
   ```bash
   cp components/NotificationCard.qml ~/.config/omarchy/plugins/<username>.notifications/components/NotificationCard.qml
   ```

3. Restart the Omarchy shell:
   ```bash
   omarchy restart shell
   ```

4. Test with:
   ```bash
   notify-send "Test" "Click the ✕ button to dismiss!"
   ```
