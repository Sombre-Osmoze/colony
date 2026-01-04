import Foundation

/// Manages WireGuard key generation and storage
public actor KeyManager {
    private var privateKey: String?
    private var publicKey: String?
    
    public init() {}
    
    /// Generate a new WireGuard key pair using wg command
    public func generateKeyPair() async throws -> (privateKey: String, publicKey: String) {
        let privKey = try await runCommand("wg", arguments: ["genkey"])
        let pubKey = try await runCommandWithInput("wg", arguments: ["pubkey"], input: privKey)
        
        self.privateKey = privKey
        self.publicKey = pubKey
        
        return (privKey, pubKey)
    }
    
    /// Get the current private key
    public func getPrivateKey() -> String? {
        privateKey
    }
    
    /// Get the current public key
    public func getPublicKey() -> String? {
        publicKey
    }
    
    /// Set keys (e.g., loaded from storage)
    public func setKeys(privateKey: String, publicKey: String) {
        self.privateKey = privateKey
        self.publicKey = publicKey
    }
    
    /// Derive public key from private key
    public func derivePublicKey(from privateKey: String) async throws -> String {
        try await runCommandWithInput("wg", arguments: ["pubkey"], input: privateKey)
    }
    
    // MARK: - Private Helpers
    
    private func runCommand(_ command: String, arguments: [String]) async throws -> String {
        try await withCheckedThrowingContinuation { continuation in
            let process = Process()
            let pipe = Pipe()
            
            process.executableURL = URL(fileURLWithPath: "/usr/bin/\(command)")
            process.arguments = arguments
            process.standardOutput = pipe
            
            do {
                try process.run()
                process.waitUntilExit()
                
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                let output = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                continuation.resume(returning: output)
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
    
    private func runCommandWithInput(_ command: String, arguments: [String], input: String) async throws -> String {
        try await withCheckedThrowingContinuation { continuation in
            let process = Process()
            let inputPipe = Pipe()
            let outputPipe = Pipe()
            
            process.executableURL = URL(fileURLWithPath: "/usr/bin/\(command)")
            process.arguments = arguments
            process.standardInput = inputPipe
            process.standardOutput = outputPipe
            
            do {
                try process.run()
                
                inputPipe.fileHandleForWriting.write(input.data(using: .utf8)!)
                inputPipe.fileHandleForWriting.closeFile()
                
                process.waitUntilExit()
                
                let data = outputPipe.fileHandleForReading.readDataToEndOfFile()
                let output = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                continuation.resume(returning: output)
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
}
