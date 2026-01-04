import Foundation

/// NATS subject constants for Colony messaging
public enum Subjects {
    /// Base prefix for all Colony subjects
    public static let prefix = "colony"
    
    /// Device registration (request/reply)
    public static let register = "\(prefix).register"
    
    /// Heartbeat / keep-alive
    public static let heartbeat = "\(prefix).heartbeat"
    
    /// Endpoint update notification
    public static let endpointUpdate = "\(prefix).endpoint.update"
    
    /// Full peer list sync (broadcast)
    public static let peersSync = "\(prefix).peers.sync"
    
    /// Peer came online notification
    public static let peerOnline = "\(prefix).peer.online"
    
    /// Peer went offline notification
    public static let peerOffline = "\(prefix).peer.offline"
    
    /// DNS resolution request (request/reply)
    public static let dnsResolve = "\(prefix).dns.resolve"
}
