import Foundation
import ColonyCore

/// Local DNS server for resolving peer names
public actor DNSServer {
    private let peerManager: PeerManager
    private let port: UInt16
    private var isRunning = false
    
    public init(peerManager: PeerManager, port: UInt16 = 5353) {
        self.peerManager = peerManager
        self.port = port
    }
    
    /// Start the DNS server
    public func start() async throws {
        guard !isRunning else { return }
        isRunning = true
        
        // TODO: Implement actual DNS server using UDP socket
        // For MVP, this is a placeholder
        // Consider using SwiftNIO for proper DNS implementation
        
        print("DNS Server started on port \(port)")
        print("Note: Full DNS implementation pending")
    }
    
    /// Stop the DNS server
    public func stop() async {
        isRunning = false
        print("DNS Server stopped")
    }
    
    /// Resolve a peer name to mesh IP
    public func resolve(name: String) async -> String? {
        // Strip .colony suffix if present
        let peerName = name.hasSuffix(".colony")
            ? String(name.dropLast(7))
            : name
        
        if let peer = await peerManager.getPeer(name: peerName) {
            return peer.meshIP
        }
        
        return nil
    }
}
