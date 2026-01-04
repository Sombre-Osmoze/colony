import Foundation
import ColonyCore

/// Unix socket server for IPC with CLI and tray apps
public actor SocketServer {
    private let socketPath: String
    private var isRunning = false
    private var handler: ((IPCCommand) async -> IPCResponse)?
    
    public init(socketPath: String = "/run/colony/colony.sock") {
        self.socketPath = socketPath
    }
    
    /// Start listening for IPC connections
    public func start(handler: @escaping (IPCCommand) async -> IPCResponse) async throws {
        guard !isRunning else { return }
        isRunning = true
        self.handler = handler
        
        // Ensure socket directory exists
        let socketDir = (socketPath as NSString).deletingLastPathComponent
        try? FileManager.default.createDirectory(atPath: socketDir, withIntermediateDirectories: true)
        
        // Remove existing socket file
        try? FileManager.default.removeItem(atPath: socketPath)
        
        // TODO: Implement actual Unix socket server
        // For MVP, this is a placeholder
        // Consider using SwiftNIO or Foundation's FileHandle for socket operations
        
        print("Socket Server started at \(socketPath)")
        print("Note: Full socket implementation pending")
    }
    
    /// Stop the socket server
    public func stop() async {
        isRunning = false
        try? FileManager.default.removeItem(atPath: socketPath)
        print("Socket Server stopped")
    }
}

// MARK: - IPC Protocol

/// Commands that can be sent via IPC
public enum IPCCommand: Codable, Sendable {
    case status
    case peers
    case connect
    case disconnect
}

/// Responses from the daemon via IPC
public enum IPCResponse: Codable, Sendable {
    case success
    case error(String)
    case status(connected: Bool, meshIP: String?, peerCount: Int)
    case peers([Peer])
}
