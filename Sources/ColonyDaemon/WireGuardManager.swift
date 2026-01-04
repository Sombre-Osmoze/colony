import Foundation
import ColonyCore

/// Manages the WireGuard interface lifecycle
public actor WireGuardManager {
    private let interfaceManager: InterfaceManager
    private let configGenerator: ConfigGenerator
    private var currentConfig: NetworkConfig?
    
    public init(interfaceManager: InterfaceManager) {
        self.interfaceManager = interfaceManager
        self.configGenerator = ConfigGenerator()
    }
    
    /// Configure WireGuard with the given parameters
    public func configure(
        privateKey: String,
        meshIP: String,
        peers: [Peer]
    ) async throws {
        let publicKey = try await derivePublicKey(from: privateKey)
        
        currentConfig = configGenerator.createNetworkConfig(
            privateKey: privateKey,
            publicKey: publicKey,
            meshIP: meshIP,
            peers: peers
        )
    }
    
    /// Start the WireGuard interface
    public func start() async throws {
        guard let config = currentConfig else {
            throw WireGuardError.notConfigured
        }
        
        try await interfaceManager.up(config: config)
    }
    
    /// Stop the WireGuard interface
    public func stop() async throws {
        try await interfaceManager.down()
    }
    
    /// Update peers without restarting interface
    public func updatePeers(_ peers: [Peer]) async throws {
        let peerConfigs = peers.map { configGenerator.createPeerConfig(from: $0) }
        try await interfaceManager.syncPeers(peerConfigs)
        
        // Update current config
        if var config = currentConfig {
            config.peers = peerConfigs
            currentConfig = config
        }
    }
    
    /// Get current interface status
    public func status() async throws -> String {
        try await interfaceManager.status()
    }
    
    /// Check if interface is running
    public func isRunning() async -> Bool {
        await interfaceManager.isUp()
    }
    
    private func derivePublicKey(from privateKey: String) async throws -> String {
        let keyManager = KeyManager()
        return try await keyManager.derivePublicKey(from: privateKey)
    }
}

public enum WireGuardError: Error {
    case notConfigured
    case interfaceError(String)
}
