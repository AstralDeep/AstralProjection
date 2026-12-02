import Foundation
import UserNotifications
import UIKit

public struct MeshRuntime {
    
    /// Prepara o sistema de notificações para a Mesh.
    /// Substitui o stub anterior para configurar permissões e registro APNs.
    public static func prepareMeshPush() {
        let center = UNUserNotificationCenter.current()
        center.delegate = MeshPushCoordinator.shared
        
        center.requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if let error = error {
                print("[MeshRuntime] Erro ao solicitar autorização de push: \(error)")
                return
            }
            
            if granted {
                DispatchQueue.main.async {
                    UIApplication.shared.registerForRemoteNotifications()
                }
                print("[MeshRuntime] Permissão de notificação concedida.")
            } else {
                print("[MeshRuntime] Permissão de notificação negada pelo proprietário.")
            }
        }
    }
    
    /// Chamado pelo AppDelegate quando o token APNs é recebido.
    public static func updatePushToken(deviceToken: Data) {
        let tokenString = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()
        print("[MeshRuntime] APNs Device Token: \(tokenString)")
        
        // Registra o token no Kernel para que o nó pessoal saiba onde enviar os wake hints
        AstralKernel.shared.registerPushToken(tokenString, platform: .ios)
    }
}
