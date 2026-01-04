import Foundation
import ColonyCore

/// Service for assigning mesh IPs to new devices
public actor IPAssignmentService {
    private let postgres: PostgresClient
    private let subnet: String
    private let startIP: Int
    private let endIP: Int
    
    public init(
        postgres: PostgresClient,
        subnet: String = "10.100.0",
        startIP: Int = 2,
        endIP: Int = 254
    ) {
        self.postgres = postgres
        self.subnet = subnet
        self.startIP = startIP
        self.endIP = endIP
    }
    
    /// Assign the next available mesh IP
    public func assignIP() async throws -> String {
        guard let ip = try await postgres.getNextAvailableMeshIP() else {
            throw IPAssignmentError.noAvailableIP
        }
        return ip
    }
    
    /// Check if an IP is available
    public func isIPAvailable(_ ip: String) async throws -> Bool {
        let devices = try await postgres.getAllDevices()
        return !devices.contains { $0.meshIP == ip }
    }
    
    /// Get count of available IPs
    public func availableIPCount() async throws -> Int {
        let devices = try await postgres.getAllDevices()
        let totalIPs = endIP - startIP + 1
        return totalIPs - devices.count
    }
}

public enum IPAssignmentError: Error {
    case noAvailableIP
    case ipAlreadyAssigned
}
