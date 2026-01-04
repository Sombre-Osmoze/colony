import Foundation
import ColonyCore

@main
struct ColonyDaemon {
    static func main() async throws {
        print("Colony Daemon starting...")
        
        let daemon = DaemonService()
        try await daemon.start()
        
        // Keep running
        await withCheckedContinuation { (_: CheckedContinuation<Void, Never>) in
            // Run forever until interrupted
        }
    }
}
