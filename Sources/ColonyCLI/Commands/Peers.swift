import ArgumentParser
import ColonyCore

struct Peers: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "List peers in the Colony mesh network"
    )
    
    @Option(name: .shortAndLong, help: "Path to daemon socket")
    var socket: String = "/run/colony/colony.sock"
    
    @Flag(name: .shortAndLong, help: "Output in JSON format")
    var json: Bool = false
    
    @Flag(name: .shortAndLong, help: "Show only online peers")
    var online: Bool = false
    
    func run() async throws {
        let client = IPCClient(socketPath: socket)
        let response = try await client.send(.peers)
        
        switch response {
        case .peers(var peers):
            if online {
                peers = peers.filter { $0.isOnline }
            }
            
            if json {
                printJSON(peers)
            } else {
                printTable(peers)
            }
            
        case .error(let message):
            print("Error: \(message)")
            
        default:
            print("Unexpected response")
        }
    }
    
    private func printTable(_ peers: [Peer]) {
        if peers.isEmpty {
            print("No peers found")
            return
        }
        
        print("Colony Mesh Peers")
        print("─────────────────────────────────────────────────────────────")
        print(String(format: "%-20s %-15s %-8s %-20s", "NAME", "MESH IP", "STATUS", "ENDPOINT"))
        print("─────────────────────────────────────────────────────────────")
        
        for peer in peers {
            let status = peer.isOnline ? "online" : "offline"
            let endpoint = peer.endpoints.first(where: { $0.isCurrent })?.addressString ?? "N/A"
            print(String(format: "%-20s %-15s %-8s %-20s", peer.name, peer.meshIP, status, endpoint))
        }
    }
    
    private func printJSON(_ peers: [Peer]) {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        
        if let data = try? encoder.encode(peers),
           let json = String(data: data, encoding: .utf8) {
            print(json)
        }
    }
}
