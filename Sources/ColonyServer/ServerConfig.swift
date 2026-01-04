import Foundation

/// Server configuration
public struct ServerConfig: Sendable {
    public let natsURL: String
    public let database: DatabaseConfig
    public let meshNetwork: MeshNetworkConfig
    
    public init(
        natsURL: String = "nats://localhost:4222",
        database: DatabaseConfig = .default,
        meshNetwork: MeshNetworkConfig = .default
    ) {
        self.natsURL = natsURL
        self.database = database
        self.meshNetwork = meshNetwork
    }
    
    /// Load configuration from environment variables
    public static func load() -> ServerConfig {
        ServerConfig(
            natsURL: ProcessInfo.processInfo.environment["NATS_URL"] ?? "nats://localhost:4222",
            database: DatabaseConfig.fromEnvironment(),
            meshNetwork: MeshNetworkConfig.fromEnvironment()
        )
    }
}

/// Database configuration
public struct DatabaseConfig: Sendable {
    public let host: String
    public let port: Int
    public let username: String
    public let password: String
    public let database: String
    
    public static let `default` = DatabaseConfig(
        host: "localhost",
        port: 5432,
        username: "colony",
        password: "colony",
        database: "colony"
    )
    
    public static func fromEnvironment() -> DatabaseConfig {
        DatabaseConfig(
            host: ProcessInfo.processInfo.environment["POSTGRES_HOST"] ?? "localhost",
            port: Int(ProcessInfo.processInfo.environment["POSTGRES_PORT"] ?? "5432") ?? 5432,
            username: ProcessInfo.processInfo.environment["POSTGRES_USER"] ?? "colony",
            password: ProcessInfo.processInfo.environment["POSTGRES_PASSWORD"] ?? "colony",
            database: ProcessInfo.processInfo.environment["POSTGRES_DB"] ?? "colony"
        )
    }
}

/// Mesh network configuration
public struct MeshNetworkConfig: Sendable {
    public let subnet: String
    public let subnetMask: Int
    public let startIP: Int
    public let endIP: Int
    
    public static let `default` = MeshNetworkConfig(
        subnet: "10.100.0",
        subnetMask: 24,
        startIP: 2,   // 10.100.0.2
        endIP: 254    // 10.100.0.254
    )
    
    public static func fromEnvironment() -> MeshNetworkConfig {
        // For now, just use defaults
        .default
    }
    
    /// Generate mesh IP from an index
    public func meshIP(at index: Int) -> String? {
        let ip = startIP + index
        guard ip <= endIP else { return nil }
        return "\(subnet).\(ip)"
    }
}
