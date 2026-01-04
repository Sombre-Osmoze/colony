import Foundation
import PostgresNIO
import NIOCore
import ColonyCore

/// PostgreSQL database client
public actor PostgresClient {
    private let config: DatabaseConfig
    private var connection: PostgresConnection?
    
    public init(config: DatabaseConfig) async throws {
        self.config = config
        try await connect()
    }
    
    private func connect() async throws {
        let configuration = PostgresConnection.Configuration(
            host: config.host,
            port: config.port,
            username: config.username,
            password: config.password,
            database: config.database,
            tls: .disable
        )
        
        connection = try await PostgresConnection.connect(
            configuration: configuration,
            id: 1,
            logger: .init(label: "colony.postgres")
        )
    }
    
    // MARK: - Device Operations
    
    public func createDevice(_ device: Device) async throws {
        guard let connection else { throw DatabaseError.notConnected }
        
        try await connection.query(
            """
            INSERT INTO devices (id, name, public_key, device_type, mesh_ip, created_at, last_seen)
            VALUES (\(device.id), \(device.name), \(device.publicKey), \(device.deviceType.rawValue), \(device.meshIP)::inet, \(device.createdAt), \(device.lastSeen))
            """,
            logger: .init(label: "colony.postgres")
        )
    }
    
    public func getDevice(id: UUID) async throws -> Device? {
        guard let connection else { throw DatabaseError.notConnected }
        
        let rows = try await connection.query(
            "SELECT id, name, public_key, device_type, mesh_ip::text, created_at, last_seen FROM devices WHERE id = \(id)",
            logger: .init(label: "colony.postgres")
        )
        
        for try await row in rows {
            return try decodeDevice(from: row)
        }
        
        return nil
    }
    
    public func getDeviceByName(_ name: String) async throws -> Device? {
        guard let connection else { throw DatabaseError.notConnected }
        
        let rows = try await connection.query(
            "SELECT id, name, public_key, device_type, mesh_ip::text, created_at, last_seen FROM devices WHERE name = \(name)",
            logger: .init(label: "colony.postgres")
        )
        
        for try await row in rows {
            return try decodeDevice(from: row)
        }
        
        return nil
    }
    
    public func getDeviceByPublicKey(_ publicKey: String) async throws -> Device? {
        guard let connection else { throw DatabaseError.notConnected }
        
        let rows = try await connection.query(
            "SELECT id, name, public_key, device_type, mesh_ip::text, created_at, last_seen FROM devices WHERE public_key = \(publicKey)",
            logger: .init(label: "colony.postgres")
        )
        
        for try await row in rows {
            return try decodeDevice(from: row)
        }
        
        return nil
    }
    
    public func getAllDevices() async throws -> [Device] {
        guard let connection else { throw DatabaseError.notConnected }
        
        var devices: [Device] = []
        let rows = try await connection.query(
            "SELECT id, name, public_key, device_type, mesh_ip::text, created_at, last_seen FROM devices ORDER BY created_at",
            logger: .init(label: "colony.postgres")
        )
        
        for try await row in rows {
            if let device = try? decodeDevice(from: row) {
                devices.append(device)
            }
        }
        
        return devices
    }
    
    public func updateLastSeen(deviceID: UUID) async throws {
        guard let connection else { throw DatabaseError.notConnected }
        
        try await connection.query(
            "UPDATE devices SET last_seen = NOW() WHERE id = \(deviceID)",
            logger: .init(label: "colony.postgres")
        )
    }
    
    public func getNextAvailableMeshIP() async throws -> String? {
        guard let connection else { throw DatabaseError.notConnected }
        
        // Get all used IPs
        let rows = try await connection.query(
            "SELECT mesh_ip::text FROM devices ORDER BY mesh_ip",
            logger: .init(label: "colony.postgres")
        )
        
        var usedIPs: Set<Int> = []
        for try await row in rows {
            if let ipString = try? row.decode(String.self, context: .default),
               let lastOctet = Int(ipString.split(separator: ".").last ?? "") {
                usedIPs.insert(lastOctet)
            }
        }
        
        // Find first available IP in range 2-254
        for i in 2...254 {
            if !usedIPs.contains(i) {
                return "10.100.0.\(i)"
            }
        }
        
        return nil
    }
    
    // MARK: - Endpoint Operations
    
    public func updateEndpoint(deviceID: UUID, ipAddress: String, port: Int, macAddress: String?) async throws {
        guard let connection else { throw DatabaseError.notConnected }
        
        // Mark all existing endpoints as not current
        try await connection.query(
            "UPDATE device_endpoints SET is_current = false WHERE device_id = \(deviceID)",
            logger: .init(label: "colony.postgres")
        )
        
        // Insert new endpoint
        if let mac = macAddress {
            try await connection.query(
                """
                INSERT INTO device_endpoints (device_id, ip_address, port, mac_address, is_current, discovered_at)
                VALUES (\(deviceID), \(ipAddress)::inet, \(port), \(mac)::macaddr, true, NOW())
                """,
                logger: .init(label: "colony.postgres")
            )
        } else {
            try await connection.query(
                """
                INSERT INTO device_endpoints (device_id, ip_address, port, is_current, discovered_at)
                VALUES (\(deviceID), \(ipAddress)::inet, \(port), true, NOW())
                """,
                logger: .init(label: "colony.postgres")
            )
        }
    }
    
    public func getCurrentEndpoints(deviceID: UUID) async throws -> [Endpoint] {
        guard let connection else { throw DatabaseError.notConnected }
        
        var endpoints: [Endpoint] = []
        let rows = try await connection.query(
            """
            SELECT id, device_id, ip_address::text, port, mac_address::text, is_current, discovered_at
            FROM device_endpoints
            WHERE device_id = \(deviceID) AND is_current = true
            """,
            logger: .init(label: "colony.postgres")
        )
        
        for try await row in rows {
            if let endpoint = try? decodeEndpoint(from: row) {
                endpoints.append(endpoint)
            }
        }
        
        return endpoints
    }
    
    // MARK: - Helpers
    
    private func decodeDevice(from row: PostgresRow) throws -> Device {
        let id = try row.decode(UUID.self, context: .default)
        let name = try row.decode(String.self, context: .default)
        let publicKey = try row.decode(String.self, context: .default)
        let deviceTypeRaw = try row.decode(String.self, context: .default)
        let meshIP = try row.decode(String.self, context: .default)
        let createdAt = try row.decode(Date.self, context: .default)
        let lastSeen = try row.decode(Date.self, context: .default)
        
        guard let deviceType = DeviceType(rawValue: deviceTypeRaw) else {
            throw DatabaseError.invalidData
        }
        
        return Device(
            id: id,
            name: name,
            publicKey: publicKey,
            deviceType: deviceType,
            meshIP: meshIP,
            createdAt: createdAt,
            lastSeen: lastSeen
        )
    }
    
    private func decodeEndpoint(from row: PostgresRow) throws -> Endpoint {
        let id = try row.decode(UUID.self, context: .default)
        let deviceID = try row.decode(UUID.self, context: .default)
        let ipAddress = try row.decode(String.self, context: .default)
        let port = try row.decode(Int.self, context: .default)
        let macAddress = try? row.decode(String?.self, context: .default)
        let isCurrent = try row.decode(Bool.self, context: .default)
        let discoveredAt = try row.decode(Date.self, context: .default)
        
        return Endpoint(
            id: id,
            deviceID: deviceID,
            ipAddress: ipAddress,
            port: UInt16(port),
            macAddress: macAddress ?? nil,
            isCurrent: isCurrent,
            discoveredAt: discoveredAt
        )
    }
}

public enum DatabaseError: Error {
    case notConnected
    case invalidData
    case queryFailed(String)
}
