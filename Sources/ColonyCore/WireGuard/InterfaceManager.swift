import Foundation

/// Manages the WireGuard network interface
public actor InterfaceManager {
    private let interfaceName: String
    private let configGenerator: ConfigGenerator
    
    public init(interfaceName: String = "colony0") {
        self.interfaceName = interfaceName
        self.configGenerator = ConfigGenerator()
    }
    
    /// Bring up the WireGuard interface with the given configuration
    public func up(config: NetworkConfig) async throws {
        let configContent = configGenerator.generateConfig(from: config)
        let configPath = "/tmp/\(interfaceName).conf"
        
        // Write config to temp file
        try configContent.write(toFile: configPath, atomically: true, encoding: .utf8)
        
        // Bring up interface
        try await runCommand("wg-quick", arguments: ["up", configPath])
    }
    
    /// Bring down the WireGuard interface
    public func down() async throws {
        try await runCommand("wg-quick", arguments: ["down", interfaceName])
    }
    
    /// Update peers without restarting interface
    public func syncPeers(_ peers: [PeerConfig]) async throws {
        for peer in peers {
            var args = ["set", interfaceName, "peer", peer.publicKey, "allowed-ips", peer.allowedIPs.joined(separator: ",")]
            
            if let endpoint = peer.endpoint {
                args.append(contentsOf: ["endpoint", endpoint])
            }
            
            if let keepalive = peer.persistentKeepalive {
                args.append(contentsOf: ["persistent-keepalive", String(keepalive)])
            }
            
            try await runCommand("wg", arguments: args)
        }
    }
    
    /// Get current interface status
    public func status() async throws -> String {
        try await runCommand("wg", arguments: ["show", interfaceName])
    }
    
    /// Check if interface is up
    public func isUp() async -> Bool {
        do {
            _ = try await status()
            return true
        } catch {
            return false
        }
    }
    
    // MARK: - Private Helpers
    
    private func runCommand(_ command: String, arguments: [String]) async throws -> String {
        try await withCheckedThrowingContinuation { continuation in
            let process = Process()
            let pipe = Pipe()
            let errorPipe = Pipe()
            
            process.executableURL = URL(fileURLWithPath: "/usr/bin/\(command)")
            process.arguments = arguments
            process.standardOutput = pipe
            process.standardError = errorPipe
            
            do {
                try process.run()
                process.waitUntilExit()
                
                if process.terminationStatus != 0 {
                    let errorData = errorPipe.fileHandleForReading.readDataToEndOfFile()
                    let errorOutput = String(data: errorData, encoding: .utf8) ?? "Unknown error"
                    continuation.resume(throwing: InterfaceError.commandFailed(errorOutput))
                    return
                }
                
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                let output = String(data: data, encoding: .utf8) ?? ""
                continuation.resume(returning: output)
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
}

/// Interface management errors
public enum InterfaceError: Error, Sendable {
    case commandFailed(String)
    case interfaceNotFound
    case configurationError(String)
}
