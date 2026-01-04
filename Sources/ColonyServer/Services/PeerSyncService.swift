import Foundation
import ColonyCore

/// Service for synchronizing peer information across devices
public actor PeerSyncService {
    private let postgres: PostgresClient
    
    public init(postgres: PostgresClient) {
        self.postgres = postgres
    }
    
    /// Get all peers with their current endpoints
    public func getAllPeers() async throws -> [Peer] {
        let devices = try await postgres.getAllDevices()
        
        var peers: [Peer] = []
        for device in devices {
            let endpoints = try await postgres.getCurrentEndpoints(deviceID: device.id)
            let peer = Peer(
                id: device.id,
                name: device.name,
                publicKey: device.publicKey,
                meshIP: device.meshIP,
                endpoints: endpoints,
                isOnline: isRecentlyOnline(device.lastSeen)
            )
            peers.append(peer)
        }
        
        return peers
    }
    
    /// Get peers that should be notified about a change
    public func getPeersToNotify(excludingDeviceID: UUID) async throws -> [Peer] {
        let allPeers = try await getAllPeers()
        return allPeers.filter { $0.id != excludingDeviceID && $0.isOnline }
    }
    
    /// Check if device was online recently
    private func isRecentlyOnline(_ lastSeen: Date) -> Bool {
        // Consider online if seen in last 2 minutes
        lastSeen.timeIntervalSinceNow > -120
    }
}
