import ArgumentParser
import ColonyCore

struct Disconnect: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "Disconnect from the Colony mesh network"
    )
    
    @Option(name: .shortAndLong, help: "Path to daemon socket")
    var socket: String = "/run/colony/colony.sock"
    
    func run() async throws {
        let client = IPCClient(socketPath: socket)
        let response = try await client.send(.disconnect)
        
        switch response {
        case .success:
            print("Disconnected from Colony mesh network")
        case .error(let message):
            print("Error: \(message)")
        default:
            print("Unexpected response")
        }
    }
}
