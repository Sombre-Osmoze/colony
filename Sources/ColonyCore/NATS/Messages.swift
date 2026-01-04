import Foundation

// MARK: - Registration Messages

/// Request to register a device with the coordination server
public struct RegisterRequest: Codable, Sendable {
    public let name: String
    public let publicKey: String
    public let deviceType: DeviceType
    
    public init(name: String, publicKey: String, deviceType: DeviceType) {
        self.name = name
        self.publicKey = publicKey
        self.deviceType = deviceType
    }
}

/// Response after successful registration
public struct RegisterResponse: Codable, Sendable {
    public let deviceID: UUID
    public let meshIP: String
    public let peers: [Peer]
    
    public init(deviceID: UUID, meshIP: String, peers: [Peer]) {
        self.deviceID = deviceID
        self.meshIP = meshIP
        self.peers = peers
    }
}

// MARK: - Heartbeat Messages

/// Heartbeat message to indicate device is alive
public struct HeartbeatMessage: Codable, Sendable {
    public let deviceID: UUID
    public let timestamp: Date
    
    public init(deviceID: UUID, timestamp: Date = Date()) {
        self.deviceID = deviceID
        self.timestamp = timestamp
    }
}

// MARK: - Endpoint Messages

/// Notification that a device's endpoint has changed
public struct EndpointUpdateMessage: Codable, Sendable {
    public let deviceID: UUID
    public let ipAddress: String
    public let port: UInt16
    public let macAddress: String?
    
    public init(deviceID: UUID, ipAddress: String, port: UInt16, macAddress: String? = nil) {
        self.deviceID = deviceID
        self.ipAddress = ipAddress
        self.port = port
        self.macAddress = macAddress
    }
}

// MARK: - Peer Sync Messages

/// Broadcast message containing full peer list
public struct PeersSyncMessage: Codable, Sendable {
    public let peers: [Peer]
    public let timestamp: Date
    
    public init(peers: [Peer], timestamp: Date = Date()) {
        self.peers = peers
        self.timestamp = timestamp
    }
}

/// Notification that a peer has come online
public struct PeerOnlineMessage: Codable, Sendable {
    public let deviceID: UUID
    public let name: String
    public let meshIP: String
    public let endpoint: Endpoint?
    
    public init(deviceID: UUID, name: String, meshIP: String, endpoint: Endpoint? = nil) {
        self.deviceID = deviceID
        self.name = name
        self.meshIP = meshIP
        self.endpoint = endpoint
    }
}

/// Notification that a peer has gone offline
public struct PeerOfflineMessage: Codable, Sendable {
    public let deviceID: UUID
    public let name: String
    public let meshIP: String
    
    public init(deviceID: UUID, name: String, meshIP: String) {
        self.deviceID = deviceID
        self.name = name
        self.meshIP = meshIP
    }
}

// MARK: - DNS Messages

/// Request to resolve a peer name to mesh IP
public struct DNSResolveRequest: Codable, Sendable {
    public let name: String
    
    public init(name: String) {
        self.name = name
    }
}

/// Response with resolved mesh IP
public struct DNSResolveResponse: Codable, Sendable {
    public let meshIP: String?
    public let error: String?
    
    public init(meshIP: String) {
        self.meshIP = meshIP
        self.error = nil
    }
    
    public init(error: String) {
        self.meshIP = nil
        self.error = error
    }
}
