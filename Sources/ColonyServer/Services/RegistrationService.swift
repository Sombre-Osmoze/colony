import Foundation
import ColonyCore

/// Service for handling device registration
public actor RegistrationService {
    private let postgres: PostgresClient
    
    public init(postgres: PostgresClient) {
        self.postgres = postgres
    }
    
    /// Register a new device or return existing device info
    public func register(request: RegisterRequest) async throws -> RegisterResponse {
        // Check if device already registered (by public key)
        if let existingDevice = try await postgres.getDeviceByPublicKey(request.publicKey) {
            // Update last seen and return existing info
            try await postgres.updateLastSeen(deviceID: existingDevice.id)
            let peers = try await getAllPeersExcept(deviceID: existingDevice.id)
            
            return RegisterResponse(
                deviceID: existingDevice.id,
                meshIP: existingDevice.meshIP,
                peers: peers
            )
        }
        
        // Assign new mesh IP
        guard let meshIP = try await postgres.getNextAvailableMeshIP() else {
            throw RegistrationError.noAvailableIP
        }
        
        // Create new device
        let device = Device(
            name: request.name,
            publicKey: request.publicKey,
            deviceType: request.deviceType,
            meshIP: meshIP
        )
        
        try await postgres.createDevice(device)
        
        // Get all other peers
        let peers = try await getAllPeersExcept(deviceID: device.id)
        
        return RegisterResponse(
            deviceID: device.id,
            meshIP: meshIP,
            peers: peers
        )
    }
    
    private func getAllPeersExcept(deviceID: UUID) async throws -> [Peer] {
        let devices = try await postgres.getAllDevices()
        
        var peers: [Peer] = []
        for device in devices where device.id != deviceID {
            let endpoints = try await postgres.getCurrentEndpoints(deviceID: device.id)
            let peer = Peer(
                id: device.id,
                name: device.name,
                publicKey: device.publicKey,
                meshIP: device.meshIP,
                endpoints: endpoints,
                isOnline: isRecentlyOnline(device.lastSeen)
            )
            peers.append(peer)
        }
        
        return peers
    }
    
    private func isRecentlyOnline(_ lastSeen: Date) -> Bool {
        // Consider online if seen in last 2 minutes
        lastSeen.timeIntervalSinceNow > -120
    }
}

public enum RegistrationError: Error {
    case noAvailableIP
    case deviceAlreadyExists
}
