import Foundation
import Nats
import MessagePacker

/// NATS client wrapper for Colony messaging
public actor NATSClient {
    private var client: Nats.Client?
    private let serverURL: String
    
    public init(serverURL: String = "nats://localhost:4222") {
        self.serverURL = serverURL
    }
    
    /// Connect to NATS server
    public func connect() async throws {
        client = try await Nats.Client.connect(serverURL)
    }
    
    /// Disconnect from NATS server
    public func disconnect() async {
        // TODO: Implement disconnect
    }
    
    /// Publish a message to a subject
    public func publish<T: Encodable & Sendable>(_ message: T, to subject: String) async throws {
        guard let client else {
            throw NATSClientError.notConnected
        }
        
        let data = try MessagePackEncoder().encode(message)
        try await client.publish(data, subject: subject)
    }
    
    /// Request-reply pattern
    public func request<Request: Encodable & Sendable, Response: Decodable & Sendable>(
        _ message: Request,
        to subject: String,
        timeout: TimeInterval = 5.0
    ) async throws -> Response {
        guard let client else {
            throw NATSClientError.notConnected
        }
        
        let requestData = try MessagePackEncoder().encode(message)
        let response = try await client.request(requestData, subject: subject)
        
        guard let responseData = response.payload else {
            throw NATSClientError.emptyResponse
        }
        
        return try MessagePackDecoder().decode(Response.self, from: responseData)
    }
    
    /// Subscribe to a subject
    public func subscribe(
        to subject: String,
        handler: @escaping @Sendable (Data) async -> Void
    ) async throws {
        guard let client else {
            throw NATSClientError.notConnected
        }
        
        let subscription = try await client.subscribe(to: subject)
        
        Task {
            for await message in subscription {
                if let payload = message.payload {
                    await handler(payload)
                }
            }
        }
    }
}

/// NATS client errors
public enum NATSClientError: Error, Sendable {
    case notConnected
    case emptyResponse
    case encodingFailed
    case decodingFailed
}
