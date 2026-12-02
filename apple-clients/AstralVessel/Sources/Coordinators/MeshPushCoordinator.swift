import Foundation
import UIKit

/// MeshPushCoordinator bridges the Rust AstralKernel events to the iOS NotificationAdapter.
final class MeshPushCoordinator {
    static let shared = MeshPushCoordinator()
    
    private let adapter = NotificationAdapter.shared
    
    private init() {}

    /// Called when the app receives an APNs device token.
    func didRegisterForRemoteNotifications(with deviceToken: Data) {
        let tokenString = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()
        print("MeshPushCoordinator: Registered with token: \(tokenString)")
        
        // In Spec 105/106, the token is provided to the local Mesh Node 
        // so it can be shared with authorized peers for wake-up signals.
        // Kernel.shared.updatePushToken(tokenString)
    }

    func didFailToRegisterForRemoteNotifications(with error: Error) {
        print("MeshPushCoordinator: Failed to register: \(error.localizedDescription)")
    }

    /// Triggered by the Rust Kernel when a signed personal-mesh log entry requires user attention.
    func handleMeshWake(payload: [String: Any]) {
        let title = payload["title"] as? String ?? "Mesh Update"
        let body = payload["body"] as? String ?? "New activity in your personal mesh."
        
        adapter.dispatchLocalNotice(title: title, body: body, userInfo: payload)
    }
    
    /// Initial setup called at app launch.
    func setup() {
        adapter.requestPermissions()
    }
}
