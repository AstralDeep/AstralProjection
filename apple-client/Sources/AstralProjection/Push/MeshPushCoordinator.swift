import Foundation
import UserNotifications
import AstralKernel // Assumindo o binding do Rust Kernel

/// Gerencia o ciclo de vida de notificações vinculadas ao proprietário da Mesh.
public final class MeshPushCoordinator: NSObject {
    public static let shared = MeshPushCoordinator()
    
    private let kernel = AstralKernel.shared
    private var currentMeshId: String? {
        return kernel.getActiveMeshIdentity()?.publicKey
    }

    /// Processa o payload da notificação recebida.
    /// O payload deve conter um 'mesh_id' para validação de posse e um 'source_id' para navegação.
    func handleNotification(payload: [AnyHashable: Any], isForeground: Bool) {
        guard let targetMeshId = payload["mesh_id"] as? String,
              let sourceId = payload["source_id"] as? String else {
            print("[MeshPush] Payload inválido ou incompleto.")
            return
        }

        // Validação de Segurança: A notificação pertence à mesh ativa neste dispositivo?
        guard targetMeshId == currentMeshId else {
            print("[MeshPush] Notificação ignorada: mesh_id não corresponde ao proprietário.")
            return
        }

        // Se estiver em foreground e já visualizando a fonte, não alerta novamente
        if isForeground && UIState.shared.activeSourceId == sourceId {
            print("[MeshPush] Usuário já visualizando a fonte. Alerta suprimido.")
            return
        }

        // Dispara a sincronização do Kernel (Opaque Wake Hint)
        kernel.sync(meshId: targetMeshId) { result in
            switch result {
            case .success:
                print("[MeshPush] Sincronização pós-wake concluída.")
                // Se o usuário tocou na notificação (ou se decidirmos navegar automaticamente)
                self.navigateToSource(sourceId: sourceId)
            case .failure(let error):
                print("[MeshPush] Falha na sincronização: \(error)")
            }
        }
    }

    private func navigateToSource(sourceId: String) {
        DispatchQueue.main.async {
            // Navega para a fonte no log assinado local
            NotificationCenter.default.post(
                name: .astralNavigateToSource,
                object: nil,
                userInfo: ["source_id": sourceId]
            )
        }
    }
}

extension MeshPushCoordinator: UNUserNotificationCenterDelegate {
    public func userNotificationCenter(_ center: UNUserNotificationCenter,
                                      willPresent notification: UNNotification,
                                      withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        let userInfo = notification.request.content.userInfo
        handleNotification(payload: userInfo, isForeground: true)
        
        // Decide se mostra o banner baseado no estado da UI
        if UIState.shared.activeSourceId == (userInfo["source_id"] as? String) {
            completionHandler([])
        } else {
            completionHandler([.banner, .sound, .badge])
        }
    }

    public func userNotificationCenter(_ center: UNUserNotificationCenter,
                                      didReceive response: UNNotificationResponse,
                                      withCompletionHandler completionHandler: @escaping () -> Void) {
        let userInfo = response.notification.request.content.userInfo
        handleNotification(payload: userInfo, isForeground: false)
        completionHandler()
    }
}

extension Notification.Name {
    static let astralNavigateToSource = Notification.Name("astralNavigateToSource")
}
