import Foundation
import ColonyCore

/// Repository for device operations
public actor DeviceRepository {
    private let postgres: PostgresClient
    
    public init(postgres: PostgresClient) {
        self.postgres = postgres
    }
    
    public func create(_ device: Device) async throws {
        try await postgres.createDevice(device)
    }
    
    public func findByID(_ id: UUID) async throws -> Device? {
        try await postgres.getDevice(id: id)
    }
    
    public func findByName(_ name: String) async throws -> Device? {
        try await postgres.getDeviceByName(name)
    }
    
    public func findByPublicKey(_ publicKey: String) async throws -> Device? {
        try await postgres.getDeviceByPublicKey(publicKey)
    }
    
    public func findAll() async throws -> [Device] {
        try await postgres.getAllDevices()
    }
    
    public func updateLastSeen(_ id: UUID) async throws {
        try await postgres.updateLastSeen(deviceID: id)
    }
}
