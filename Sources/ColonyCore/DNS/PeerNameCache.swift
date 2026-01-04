import Foundation

/// Cache for peer name to IP mappings with TTL support
public actor PeerNameCache {
    private struct CacheEntry {
        let meshIP: String
        let expiresAt: Date
    }
    
    private var cache: [String: CacheEntry] = [:]
    private let defaultTTL: TimeInterval
    
    public init(defaultTTL: TimeInterval = 300) { // 5 minutes default
        self.defaultTTL = defaultTTL
    }
    
    /// Get mesh IP for a peer name
    public func get(name: String) -> String? {
        guard let entry = cache[name.lowercased()] else {
            return nil
        }
        
        // Check if expired
        if entry.expiresAt < Date() {
            cache.removeValue(forKey: name.lowercased())
            return nil
        }
        
        return entry.meshIP
    }
    
    /// Set mesh IP for a peer name
    public func set(name: String, meshIP: String, ttl: TimeInterval? = nil) {
        let entry = CacheEntry(
            meshIP: meshIP,
            expiresAt: Date().addingTimeInterval(ttl ?? defaultTTL)
        )
        cache[name.lowercased()] = entry
    }
    
    /// Remove entry from cache
    public func remove(name: String) {
        cache.removeValue(forKey: name.lowercased())
    }
    
    /// Clear all cache entries
    public func clear() {
        cache.removeAll()
    }
    
    /// Remove expired entries
    public func prune() {
        let now = Date()
        cache = cache.filter { $0.value.expiresAt > now }
    }
    
    /// Update cache from peer list
    public func updateFromPeers(_ peers: [Peer]) {
        for peer in peers {
            set(name: peer.name, meshIP: peer.meshIP)
        }
    }
}
