import Foundation
import MessagePacker

/// Service that keeps peers synchronized via NATS subscriptions
public actor SyncService {
    private let natsClient: NATSClient
    private let peerManager: PeerManager
    private var isRunning = false
    
    public init(natsClient: NATSClient, peerManager: PeerManager) {
        self.natsClient = natsClient
        self.peerManager = peerManager
    }
    
    /// Start listening for peer sync messages
    public func start() async throws {
        guard !isRunning else { return }
        isRunning = true
        
        // Subscribe to peer sync broadcasts
        try await natsClient.subscribe(to: Subjects.peersSync) { [weak self] data in
            await self?.handlePeersSync(data)
        }
        
        // Subscribe to peer online notifications
        try await natsClient.subscribe(to: Subjects.peerOnline) { [weak self] data in
            await self?.handlePeerOnline(data)
        }
        
        // Subscribe to peer offline notifications
        try await natsClient.subscribe(to: Subjects.peerOffline) { [weak self] data in
            await self?.handlePeerOffline(data)
        }
    }
    
    /// Stop the sync service
    public func stop() {
        isRunning = false
    }
    
    private func handlePeersSync(_ data: Data) async {
        do {
            let message = try MessagePackDecoder().decode(PeersSyncMessage.self, from: data)
            await peerManager.replaceAllPeers(message.peers)
        } catch {
            // TODO: Log error
        }
    }
    
    private func handlePeerOnline(_ data: Data) async {
        do {
            let message = try MessagePackDecoder().decode(PeerOnlineMessage.self, from: data)
            await peerManager.setPeerOnline(id: message.deviceID, online: true)
        } catch {
            // TODO: Log error
        }
    }
    
    private func handlePeerOffline(_ data: Data) async {
        do {
            let message = try MessagePackDecoder().decode(PeerOfflineMessage.self, from: data)
            await peerManager.setPeerOnline(id: message.deviceID, online: false)
        } catch {
            // TODO: Log error
        }
    }
}
