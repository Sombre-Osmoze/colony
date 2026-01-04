import Foundation

/// Represents a network endpoint (IP:port) for a device
public struct Endpoint: Codable, Sendable, Identifiable {
    public let id: UUID
    public let deviceID: UUID
    public let ipAddress: String
    public let port: UInt16
    public let macAddress: String?
    public var isCurrent: Bool
    public let discoveredAt: Date
    
    public init(
        id: UUID = UUID(),
        deviceID: UUID,
        ipAddress: String,
        port: UInt16,
        macAddress: String? = nil,
        isCurrent: Bool = true,
        discoveredAt: Date = Date()
    ) {
        self.id = id
        self.deviceID = deviceID
        self.ipAddress = ipAddress
        self.port = port
        self.macAddress = macAddress
        self.isCurrent = isCurrent
        self.discoveredAt = discoveredAt
    }
    
    /// Returns endpoint as "ip:port" string
    public var addressString: String {
        "\(ipAddress):\(port)"
    }
}
