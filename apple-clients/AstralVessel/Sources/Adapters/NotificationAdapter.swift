import Foundation
import UserNotifications
#if canImport(UIKit)
import UIKit
#endif

/// NotificationAdapter handles the interaction with iOS UserNotifications framework.
/// It manages permissions, local notification scheduling, and user interaction (taps).
final class NotificationAdapter: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationAdapter()

    private let center = UNUserNotificationCenter.current()
    private var isEnabled: Bool {
        return Bundle.main.object(forInfoDictionaryKey: "ASTRALLocalMeshNotifications") as? Bool ?? false
    }

    override private init() {
        super.init()
        if isEnabled {
            center.delegate = self
        }
    }

    /// Requests permission from the user to show notifications.
    func requestPermissions() {
        guard isEnabled else { return }

        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("NotificationAdapter: Permission request failed: \(error.localizedDescription)")
                return
            }
            if granted {
                #if canImport(UIKit)
                DispatchQueue.main.async {
                    UIApplication.shared.registerForRemoteNotifications()
                }
                #endif
            }
        }
    }

    /// Dispatches a local notification based on a mesh event.
    /// - Parameters:
    ///   - title: The title of the notification.
    ///   - body: The message content.
    ///   - userInfo: Metadata for navigation (e.g., mesh ticket or peer ID).
    func dispatchLocalNotice(title: String, body: String, userInfo: [AnyHashable: Any] = [:]) {
        guard isEnabled else { return }

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.userInfo = userInfo

        // Trigger immediately
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 0.1, repeats: false)
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)

        center.add(request) { error in
            if let error = error {
                print("NotificationAdapter: Failed to schedule notification: \(error.localizedDescription)")
            }
        }
    }

    // MARK: - UNUserNotificationCenterDelegate

    /// Handles notifications that arrive while the app is in the foreground.
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        // Show the banner even if the app is open
        #if os(iOS)
        if #available(iOS 14.0, *) {
            completionHandler([.banner, .list, .sound])
        } else {
            completionHandler([.alert, .sound])
        }
        #else
        completionHandler([.alert, .sound])
        #endif
    }

    /// Handles the user's response to a notification (e.g., tapping it).
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let userInfo = response.notification.request.content.userInfo

        // Logic for tap navigation
        NotificationCenter.default.post(
            name: .AstralMeshNavigateToEvent,
            object: nil,
            userInfo: userInfo
        )

        completionHandler()
    }
}

extension Notification.Name {
    static let AstralMeshNavigateToEvent = Notification.Name("AstralMeshNavigateToEvent")
}
