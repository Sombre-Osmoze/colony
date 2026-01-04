import Foundation

/// Represents a peer in the mesh network with connection details
public struct Peer: Codable, Sendable, Identifiable {
    public let id: UUID
    public let name: String
    public let publicKey: String
    public let meshIP: String
    public var endpoints: [Endpoint]
    public var isOnline: Bool
    
    public init(
        id: UUID,
        name: String,
        publicKey: String,
        meshIP: String,
        endpoints: [Endpoint] = [],
        isOnline: Bool = false
    ) {
        self.id = id
        self.name = name
        self.publicKey = publicKey
        self.meshIP = meshIP
        self.endpoints = endpoints
        self.isOnline = isOnline
    }
}
