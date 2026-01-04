import Foundation

/// Manages the list of peers and their state
public actor PeerManager {
    private var peers: [UUID: Peer] = [:]
    
    public init() {}
    
    /// Add or update a peer
    public func upsertPeer(_ peer: Peer) {
        peers[peer.id] = peer
    }
    
    /// Remove a peer by ID
    public func removePeer(id: UUID) {
        peers.removeValue(forKey: id)
    }
    
    /// Get a peer by ID
    public func getPeer(id: UUID) -> Peer? {
        peers[id]
    }
    
    /// Get a peer by name
    public func getPeer(name: String) -> Peer? {
        peers.values.first { $0.name == name }
    }
    
    /// Get a peer by mesh IP
    public func getPeer(meshIP: String) -> Peer? {
        peers.values.first { $0.meshIP == meshIP }
    }
    
    /// Get all peers
    public func getAllPeers() -> [Peer] {
        Array(peers.values)
    }
    
    /// Get online peers only
    public func getOnlinePeers() -> [Peer] {
        peers.values.filter { $0.isOnline }
    }
    
    /// Update peer online status
    public func setPeerOnline(id: UUID, online: Bool) {
        if var peer = peers[id] {
            peer.isOnline = online
            peers[id] = peer
        }
    }
    
    /// Update peer endpoints
    public func updatePeerEndpoints(id: UUID, endpoints: [Endpoint]) {
        if var peer = peers[id] {
            peer.endpoints = endpoints
            peers[id] = peer
        }
    }
    
    /// Replace all peers (from sync message)
    public func replaceAllPeers(_ newPeers: [Peer]) {
        peers = Dictionary(uniqueKeysWithValues: newPeers.map { ($0.id, $0) })
    }
}
