import UIKit

/// Extension to handle AppDelegate boilerplate for notifications.
extension AppDelegate {
    
    func application(_ application: UIApplication, 
                     didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        MeshPushCoordinator.shared.didRegisterForRemoteNotifications(with: deviceToken)
    }
    
    func application(_ application: UIApplication, 
                     didFailToRegisterForRemoteNotificationsWithError error: Error) {
        MeshPushCoordinator.shared.didFailToRegisterForRemoteNotifications(with: error)
    }
    
    /// Handles silent push notifications used to wake the AstralKernel.
    func application(_ application: UIApplication, 
                     didReceiveRemoteNotification userInfo: [AnyHashable : Any], 
                     fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        
        // Wake the mesh background process
        // MeshBackgroundWake.shared.process(userInfo)
        
        // If the payload contains immediate display data:
        if let meshData = userInfo["mesh"] as? [String: Any] {
            MeshPushCoordinator.shared.handleMeshWake(payload: meshData)
            completionHandler(.newData)
        } else {
            completionHandler(.noData)
        }
    }
}
