import Foundation

/// Device types supported by Colony
public enum DeviceType: String, Codable, Sendable {
    case ios
    case linuxGTK = "linux_gtk"
    case linuxQt = "linux_qt"
    case linuxCLI = "linux_cli"
    case macos
    case windows
    case android
}

/// Represents a device in the Colony mesh network
public struct Device: Codable, Sendable, Identifiable {
    public let id: UUID
    public var name: String
    public let publicKey: String
    public let deviceType: DeviceType
    public let meshIP: String
    public let createdAt: Date
    public var lastSeen: Date
    
    public init(
        id: UUID = UUID(),
        name: String,
        publicKey: String,
        deviceType: DeviceType,
        meshIP: String,
        createdAt: Date = Date(),
        lastSeen: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.publicKey = publicKey
        self.deviceType = deviceType
        self.meshIP = meshIP
        self.createdAt = createdAt
        self.lastSeen = lastSeen
    }
}
