import Foundation

/// Generates WireGuard configuration files
public struct ConfigGenerator: Sendable {
    
    public init() {}
    
    /// Generate WireGuard interface configuration
    public func generateConfig(from networkConfig: NetworkConfig) -> String {
        var config = """
        [Interface]
        PrivateKey = \(networkConfig.privateKey)
        Address = \(networkConfig.meshIP)/24
        ListenPort = \(networkConfig.listenPort)
        
        """
        
        for peer in networkConfig.peers {
            config += generatePeerSection(peer)
        }
        
        return config
    }
    
    /// Generate a single peer section
    private func generatePeerSection(_ peer: PeerConfig) -> String {
        var section = """
        [Peer]
        PublicKey = \(peer.publicKey)
        AllowedIPs = \(peer.allowedIPs.joined(separator: ", "))
        
        """
        
        if let endpoint = peer.endpoint {
            section += "Endpoint = \(endpoint)\n"
        }
        
        if let keepalive = peer.persistentKeepalive {
            section += "PersistentKeepalive = \(keepalive)\n"
        }
        
        section += "\n"
        return section
    }
    
    /// Create PeerConfig from a Peer model
    public func createPeerConfig(from peer: Peer) -> PeerConfig {
        let endpoint = peer.endpoints.first(where: { $0.isCurrent })?.addressString
        
        return PeerConfig(
            publicKey: peer.publicKey,
            allowedIPs: ["\(peer.meshIP)/32"],
            endpoint: endpoint,
            persistentKeepalive: 25
        )
    }
    
    /// Create full NetworkConfig from device info and peers
    public func createNetworkConfig(
        privateKey: String,
        publicKey: String,
        meshIP: String,
        listenPort: UInt16 = 51820,
        peers: [Peer]
    ) -> NetworkConfig {
        let peerConfigs = peers.map { createPeerConfig(from: $0) }
        
        return NetworkConfig(
            privateKey: privateKey,
            publicKey: publicKey,
            meshIP: meshIP,
            listenPort: listenPort,
            peers: peerConfigs
        )
    }
}
