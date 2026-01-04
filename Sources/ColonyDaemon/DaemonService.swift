import Foundation
import ColonyCore

/// Main daemon service that orchestrates all components
public actor DaemonService {
    private let config: DaemonConfig
    private let natsClient: NATSClient
    private let peerManager: PeerManager
    private let syncService: SyncService
    private let keyManager: KeyManager
    private let interfaceManager: InterfaceManager
    private let wireguardManager: WireGuardManager
    private let dnsServer: DNSServer
    private let socketServer: SocketServer
    
    private var deviceID: UUID?
    private var meshIP: String?
    private var isRunning = false
    
    public init(config: DaemonConfig = .load()) {
        self.config = config
        self.natsClient = NATSClient(serverURL: config.natsURL)
        self.peerManager = PeerManager()
        self.syncService = SyncService(natsClient: natsClient, peerManager: peerManager)
        self.keyManager = KeyManager()
        self.interfaceManager = InterfaceManager(interfaceName: config.interfaceName)
        self.wireguardManager = WireGuardManager(interfaceManager: interfaceManager)
        self.dnsServer = DNSServer(peerManager: peerManager, port: config.dnsPort)
        self.socketServer = SocketServer(socketPath: config.socketPath)
    }
    
    /// Start the daemon
    public func start() async throws {
        guard !isRunning else { return }
        isRunning = true
        
        print("Connecting to NATS server: \(config.natsURL)")
        try await natsClient.connect()
        
        // Load or generate keys
        let (privateKey, publicKey) = try await loadOrGenerateKeys()
        
        // Register with coordination server
        print("Registering with coordination server...")
        let registration = Registration(natsClient: natsClient)
        let response = try await registration.register(
            name: config.deviceName,
            publicKey: publicKey,
            deviceType: config.deviceType
        )
        
        deviceID = response.deviceID
        meshIP = response.meshIP
        
        print("Registered as: \(config.deviceName)")
        print("Device ID: \(response.deviceID)")
        print("Mesh IP: \(response.meshIP)")
        
        // Update peer list
        for peer in response.peers {
            await peerManager.upsertPeer(peer)
        }
        
        // Start sync service
        try await syncService.start()
        
        // Configure and start WireGuard
        print("Starting WireGuard interface...")
        try await wireguardManager.configure(
            privateKey: privateKey,
            meshIP: response.meshIP,
            peers: response.peers
        )
        try await wireguardManager.start()
        
        // Start DNS server
        print("Starting local DNS server on port \(config.dnsPort)...")
        try await dnsServer.start()
        
        // Start IPC socket server
        print("Starting IPC socket server...")
        try await socketServer.start { [weak self] command in
            await self?.handleIPCCommand(command)
        }
        
        // Start heartbeat loop
        Task {
            await heartbeatLoop()
        }
        
        print("Colony Daemon running")
    }
    
    /// Stop the daemon
    public func stop() async throws {
        guard isRunning else { return }
        isRunning = false
        
        await dnsServer.stop()
        await socketServer.stop()
        try await wireguardManager.stop()
        await natsClient.disconnect()
        
        print("Colony Daemon stopped")
    }
    
    // MARK: - Private Methods
    
    private func loadOrGenerateKeys() async throws -> (privateKey: String, publicKey: String) {
        // TODO: Load from secure storage if exists
        // For now, always generate new keys
        return try await keyManager.generateKeyPair()
    }
    
    private func heartbeatLoop() async {
        let registration = Registration(natsClient: natsClient)
        
        while isRunning {
            if let deviceID {
                do {
                    try await registration.sendHeartbeat(deviceID: deviceID)
                } catch {
                    print("Heartbeat failed: \(error)")
                }
            }
            
            try? await Task.sleep(nanoseconds: 30_000_000_000) // 30 seconds
        }
    }
    
    private func handleIPCCommand(_ command: IPCCommand) async -> IPCResponse {
        switch command {
        case .status:
            let isUp = await interfaceManager.isUp()
            let peers = await peerManager.getAllPeers()
            return .status(connected: isUp, meshIP: meshIP, peerCount: peers.count)
            
        case .peers:
            let peers = await peerManager.getAllPeers()
            return .peers(peers)
            
        case .connect:
            do {
                try await wireguardManager.start()
                return .success
            } catch {
                return .error(error.localizedDescription)
            }
            
        case .disconnect:
            do {
                try await wireguardManager.stop()
                return .success
            } catch {
                return .error(error.localizedDescription)
            }
        }
    }
}

/// Daemon configuration
public struct DaemonConfig: Sendable {
    public let natsURL: String
    public let deviceName: String
    public let deviceType: DeviceType
    public let interfaceName: String
    public let dnsPort: UInt16
    public let socketPath: String
    
    public static func load() -> DaemonConfig {
        let hostname = ProcessInfo.processInfo.hostName
        
        return DaemonConfig(
            natsURL: ProcessInfo.processInfo.environment["COLONY_NATS_URL"] ?? "nats://localhost:4222",
            deviceName: ProcessInfo.processInfo.environment["COLONY_DEVICE_NAME"] ?? hostname,
            deviceType: .linuxCLI,
            interfaceName: ProcessInfo.processInfo.environment["COLONY_INTERFACE"] ?? "colony0",
            dnsPort: UInt16(ProcessInfo.processInfo.environment["COLONY_DNS_PORT"] ?? "5353") ?? 5353,
            socketPath: ProcessInfo.processInfo.environment["COLONY_SOCKET"] ?? "/run/colony/colony.sock"
        )
    }
}
