import Foundation
import ColonyCore
import PostgresNIO

@main
struct ColonyServer {
    static func main() async throws {
        print("Colony Server starting...")
        
        let config = ServerConfig.load()
        
        // Initialize services
        let postgres = try await PostgresClient(config: config.database)
        let natsHandler = NATSHandler(
            serverURL: config.natsURL,
            postgres: postgres
        )
        
        // Start services
        try await natsHandler.start()
        
        print("Colony Server running on NATS: \(config.natsURL)")
        print("Press Ctrl+C to stop")
        
        // Keep running
        await withCheckedContinuation { (_: CheckedContinuation<Void, Never>) in
            // Run forever until interrupted
        }
    }
}
