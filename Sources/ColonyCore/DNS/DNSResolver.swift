import Foundation

/// Local DNS resolver that maps peer names to mesh IPs
public actor DNSResolver {
    private let peerManager: PeerManager
    private let natsClient: NATSClient
    private let domain: String
    
    public init(peerManager: PeerManager, natsClient: NATSClient, domain: String = "colony") {
        self.peerManager = peerManager
        self.natsClient = natsClient
        self.domain = domain
    }
    
    /// Resolve a peer name to mesh IP
    /// First checks local cache, then queries coordination server
    public func resolve(name: String) async -> String? {
        // Strip domain suffix if present (e.g., "laptop.colony" -> "laptop")
        let peerName = name.hasSuffix(".\(domain)") 
            ? String(name.dropLast(domain.count + 1)) 
            : name
        
        // Check local peer cache first
        if let peer = await peerManager.getPeer(name: peerName) {
            return peer.meshIP
        }
        
        // Query coordination server
        do {
            let request = DNSResolveRequest(name: peerName)
            let response: DNSResolveResponse = try await natsClient.request(
                request,
                to: Subjects.dnsResolve,
                timeout: 2.0
            )
            return response.meshIP
        } catch {
            return nil
        }
    }
    
    /// Get all known DNS entries
    public func getAllEntries() async -> [(name: String, ip: String)] {
        let peers = await peerManager.getAllPeers()
        return peers.map { ($0.name, $0.meshIP) }
    }
    
    /// Get FQDN for a peer name
    public func fqdn(for name: String) -> String {
        "\(name).\(domain)"
    }
}
