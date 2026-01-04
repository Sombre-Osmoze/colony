import Foundation
import ColonyCore
import Nats
import MessagePacker

/// Handles NATS message subscriptions and routing
public actor NATSHandler {
    private let serverURL: String
    private var client: Nats.Client?
    private let postgres: PostgresClient
    private let registrationService: RegistrationService
    private let peerSyncService: PeerSyncService
    private let ipAssignmentService: IPAssignmentService
    
    public init(serverURL: String, postgres: PostgresClient) {
        self.serverURL = serverURL
        self.postgres = postgres
        self.registrationService = RegistrationService(postgres: postgres)
        self.peerSyncService = PeerSyncService(postgres: postgres)
        self.ipAssignmentService = IPAssignmentService(postgres: postgres)
    }
    
    /// Start the NATS handler and subscribe to all subjects
    public func start() async throws {
        client = try await Nats.Client.connect(serverURL)
        
        // Subscribe to all subjects
        try await subscribeToRegistration()
        try await subscribeToHeartbeat()
        try await subscribeToEndpointUpdate()
        try await subscribeToDNSResolve()
        
        print("NATS handler started, subscribed to all subjects")
    }
    
    /// Stop the NATS handler
    public func stop() async {
        // TODO: Implement disconnect
        client = nil
    }
    
    // MARK: - Subscriptions
    
    private func subscribeToRegistration() async throws {
        guard let client else { return }
        
        let subscription = try await client.subscribe(to: Subjects.register)
        
        Task {
            for await message in subscription {
                await handleRegistration(message)
            }
        }
    }
    
    private func subscribeToHeartbeat() async throws {
        guard let client else { return }
        
        let subscription = try await client.subscribe(to: Subjects.heartbeat)
        
        Task {
            for await message in subscription {
                await handleHeartbeat(message)
            }
        }
    }
    
    private func subscribeToEndpointUpdate() async throws {
        guard let client else { return }
        
        let subscription = try await client.subscribe(to: Subjects.endpointUpdate)
        
        Task {
            for await message in subscription {
                await handleEndpointUpdate(message)
            }
        }
    }
    
    private func subscribeToDNSResolve() async throws {
        guard let client else { return }
        
        let subscription = try await client.subscribe(to: Subjects.dnsResolve)
        
        Task {
            for await message in subscription {
                await handleDNSResolve(message)
            }
        }
    }
    
    // MARK: - Message Handlers
    
    private func handleRegistration(_ message: Nats.Message) async {
        guard let payload = message.payload,
              let replyTo = message.replyTo else { return }
        
        do {
            let request = try MessagePackDecoder().decode(RegisterRequest.self, from: payload)
            let response = try await registrationService.register(request: request)
            
            let responseData = try MessagePackEncoder().encode(response)
            try await client?.publish(responseData, subject: replyTo)
            
            // Broadcast peer sync after new registration
            await broadcastPeerSync()
            
        } catch {
            print("Registration error: \(error)")
        }
    }
    
    private func handleHeartbeat(_ message: Nats.Message) async {
        guard let payload = message.payload else { return }
        
        do {
            let heartbeat = try MessagePackDecoder().decode(HeartbeatMessage.self, from: payload)
            try await postgres.updateLastSeen(deviceID: heartbeat.deviceID)
        } catch {
            print("Heartbeat error: \(error)")
        }
    }
    
    private func handleEndpointUpdate(_ message: Nats.Message) async {
        guard let payload = message.payload else { return }
        
        do {
            let update = try MessagePackDecoder().decode(EndpointUpdateMessage.self, from: payload)
            try await postgres.updateEndpoint(
                deviceID: update.deviceID,
                ipAddress: update.ipAddress,
                port: update.port,
                macAddress: update.macAddress
            )
            
            // Broadcast peer sync after endpoint update
            await broadcastPeerSync()
            
        } catch {
            print("Endpoint update error: \(error)")
        }
    }
    
    private func handleDNSResolve(_ message: Nats.Message) async {
        guard let payload = message.payload,
              let replyTo = message.replyTo else { return }
        
        do {
            let request = try MessagePackDecoder().decode(DNSResolveRequest.self, from: payload)
            
            let response: DNSResolveResponse
            if let device = try await postgres.getDeviceByName(request.name) {
                response = DNSResolveResponse(meshIP: device.meshIP)
            } else {
                response = DNSResolveResponse(error: "not_found")
            }
            
            let responseData = try MessagePackEncoder().encode(response)
            try await client?.publish(responseData, subject: replyTo)
            
        } catch {
            print("DNS resolve error: \(error)")
        }
    }
    
    // MARK: - Broadcasting
    
    private func broadcastPeerSync() async {
        do {
            let peers = try await peerSyncService.getAllPeers()
            let message = PeersSyncMessage(peers: peers)
            let data = try MessagePackEncoder().encode(message)
            try await client?.publish(data, subject: Subjects.peersSync)
        } catch {
            print("Peer sync broadcast error: \(error)")
        }
    }
}
