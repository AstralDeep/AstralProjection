import UIKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(_ application: UIApplication, 
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        // Inicializa o suporte a notificações da Mesh
        MeshRuntime.prepareMeshPush()
        
        return true
    }

    func application(_ application: UIApplication, 
                     didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        // Encaminha o token para o MeshRuntime
        MeshRuntime.updatePushToken(deviceToken: deviceToken)
    }

    func application(_ application: UIApplication, 
                     didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("[AppDelegate] Falha ao registrar para notificações remotas: \(error)")
    }
}
