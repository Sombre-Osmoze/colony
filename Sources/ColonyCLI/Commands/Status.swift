import ArgumentParser
import ColonyCore

struct Status: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "Show Colony mesh network status"
    )
    
    @Option(name: .shortAndLong, help: "Path to daemon socket")
    var socket: String = "/run/colony/colony.sock"
    
    @Flag(name: .shortAndLong, help: "Output in JSON format")
    var json: Bool = false
    
    func run() async throws {
        let client = IPCClient(socketPath: socket)
        let response = try await client.send(.status)
        
        switch response {
        case .status(let connected, let meshIP, let peerCount):
            if json {
                let output = """
                {
                  "connected": \(connected),
                  "meshIP": \(meshIP.map { "\"\($0)\"" } ?? "null"),
                  "peerCount": \(peerCount)
                }
                """
                print(output)
            } else {
                print("Colony Mesh Network Status")
                print("──────────────────────────")
                print("Connected:   \(connected ? "Yes" : "No")")
                print("Mesh IP:     \(meshIP ?? "N/A")")
                print("Peers:       \(peerCount)")
            }
            
        case .error(let message):
            print("Error: \(message)")
            
        default:
            print("Unexpected response")
        }
    }
}
