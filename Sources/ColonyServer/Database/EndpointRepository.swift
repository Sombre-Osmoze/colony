import Foundation
import ColonyCore

/// Repository for endpoint operations
public actor EndpointRepository {
    private let postgres: PostgresClient
    
    public init(postgres: PostgresClient) {
        self.postgres = postgres
    }
    
    public func updateEndpoint(
        deviceID: UUID,
        ipAddress: String,
        port: Int,
        macAddress: String?
    ) async throws {
        try await postgres.updateEndpoint(
            deviceID: deviceID,
            ipAddress: ipAddress,
            port: port,
            macAddress: macAddress
        )
    }
    
    public func getCurrentEndpoints(deviceID: UUID) async throws -> [Endpoint] {
        try await postgres.getCurrentEndpoints(deviceID: deviceID)
    }
}
