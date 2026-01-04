import ArgumentParser
import ColonyCore

struct Connect: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "Connect to the Colony mesh network"
    )
    
    @Option(name: .shortAndLong, help: "Path to daemon socket")
    var socket: String = "/run/colony/colony.sock"
    
    func run() async throws {
        let client = IPCClient(socketPath: socket)
        let response = try await client.send(.connect)
        
        switch response {
        case .success:
            print("Connected to Colony mesh network")
        case .error(let message):
            print("Error: \(message)")
        default:
            print("Unexpected response")
        }
    }
}
