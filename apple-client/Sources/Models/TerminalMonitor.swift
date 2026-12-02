import Foundation

/// Swift representation of the TerminalMonitor contract.
struct TerminalMonitor: Codable {
    let nodeId: String
    let nodeName: String?
    let isOnline: Bool
    let isSupported: Bool
    let logs: [String]

    enum CodingKeys: String, CodingKey {
        case nodeId = "node_id"
        case nodeName = "node_name"
        case isOnline = "is_online"
        case isSupported = "is_supported"
        case logs
    }

    var displayName: String {
        return nodeName ?? "Node[\(nodeId.prefix(8))]"
    }
}
