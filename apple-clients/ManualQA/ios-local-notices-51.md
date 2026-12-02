# Manual QA: iOS Local Notifications (Issue #51)

This test plan qualifies the iOS notification adapter on physical hardware.

## Prerequisites
- Physical iPhone (APNs does not work on Simulators).
- Xcode 15+.
- Valid Apple Developer Team (for Push Entitlements).

## Setup
1. Open `AstralVessel.xcodeproj`.
2. Navigate to `Info.plist`.
3. Ensure `ASTRALLocalMeshNotifications` is set to `YES`.
4. Ensure "Push Notifications" and "Background Modes (Remote notifications)" are enabled in **Signing & Capabilities**.

## Test Cases

### 1. Permission Request
- **Action:** Launch the app for the first time.
- **Expected:** The OS prompt for notification permissions appears.
- **Action:** Grant permission.

### 2. Foreground Notification
- **Action:** With the app open, trigger a mesh wake event (via mock or kernel signal).
- **Expected:** A notification banner appears at the top of the screen (handled by `willPresent`).

### 3. Background Notification & Tap Navigation
- **Action:** Move the app to the background.
- **Action:** Trigger a mesh wake event.
- **Expected:** Notification appears in the iOS Notification Center.
- **Action:** Tap the notification.
- **Expected:** App opens and navigates to the relevant mesh event view (verify via logs for `AstralMeshNavigateToEvent`).

### 4. Feature Flagging
- **Action:** Set `ASTRALLocalMeshNotifications` to `NO` in `Info.plist`.
- **Action:** Re-run the app and trigger an event.
- **Expected:** No notification prompt or banner appears.

## Verification
- [ ] APNs Token captured in logs.
- [ ] Local banner displays correct mesh content.
- [ ] Tap response triggers navigation event.
