import Foundation

/// WireGuard network configuration for a device
public struct NetworkConfig: Codable, Sendable {
    public let privateKey: String
    public let publicKey: String
    public let meshIP: String
    public let listenPort: UInt16
    public var peers: [PeerConfig]
    
    public init(
        privateKey: String,
        publicKey: String,
        meshIP: String,
        listenPort: UInt16 = 51820,
        peers: [PeerConfig] = []
    ) {
        self.privateKey = privateKey
        self.publicKey = publicKey
        self.meshIP = meshIP
        self.listenPort = listenPort
        self.peers = peers
    }
}

/// WireGuard peer configuration
public struct PeerConfig: Codable, Sendable {
    public let publicKey: String
    public let allowedIPs: [String]
    public let endpoint: String?
    public let persistentKeepalive: UInt16?
    
    public init(
        publicKey: String,
        allowedIPs: [String],
        endpoint: String? = nil,
        persistentKeepalive: UInt16? = 25
    ) {
        self.publicKey = publicKey
        self.allowedIPs = allowedIPs
        self.endpoint = endpoint
        self.persistentKeepalive = persistentKeepalive
    }
}
