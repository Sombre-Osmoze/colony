import Foundation

/// Handles device registration with the coordination server
public struct Registration: Sendable {
    private let natsClient: NATSClient
    
    public init(natsClient: NATSClient) {
        self.natsClient = natsClient
    }
    
    /// Register this device with the coordination server
    public func register(
        name: String,
        publicKey: String,
        deviceType: DeviceType
    ) async throws -> RegisterResponse {
        let request = RegisterRequest(
            name: name,
            publicKey: publicKey,
            deviceType: deviceType
        )
        
        return try await natsClient.request(
            request,
            to: Subjects.register,
            timeout: 10.0
        )
    }
    
    /// Send heartbeat to indicate device is still alive
    public func sendHeartbeat(deviceID: UUID) async throws {
        let message = HeartbeatMessage(deviceID: deviceID)
        try await natsClient.publish(message, to: Subjects.heartbeat)
    }
    
    /// Report updated endpoint information
    public func updateEndpoint(
        deviceID: UUID,
        ipAddress: String,
        port: UInt16,
        macAddress: String? = nil
    ) async throws {
        let message = EndpointUpdateMessage(
            deviceID: deviceID,
            ipAddress: ipAddress,
            port: port,
            macAddress: macAddress
        )
        try await natsClient.publish(message, to: Subjects.endpointUpdate)
    }
}
