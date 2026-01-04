import Testing
@testable import ColonyCore

@Suite("Device Model Tests")
struct DeviceTests {
    
    @Test("Device initialization")
    func testDeviceInit() {
        let device = Device(
            name: "test-device",
            publicKey: "test-public-key",
            deviceType: .linuxCLI,
            meshIP: "10.100.0.2"
        )
        
        #expect(device.name == "test-device")
        #expect(device.publicKey == "test-public-key")
        #expect(device.deviceType == .linuxCLI)
        #expect(device.meshIP == "10.100.0.2")
    }
    
    @Test("Device encoding/decoding")
    func testDeviceCodable() throws {
        let device = Device(
            name: "test-device",
            publicKey: "test-public-key",
            deviceType: .linuxGTK,
            meshIP: "10.100.0.5"
        )
        
        let encoder = JSONEncoder()
        let data = try encoder.encode(device)
        
        let decoder = JSONDecoder()
        let decoded = try decoder.decode(Device.self, from: data)
        
        #expect(decoded.name == device.name)
        #expect(decoded.publicKey == device.publicKey)
        #expect(decoded.deviceType == device.deviceType)
        #expect(decoded.meshIP == device.meshIP)
    }
}

@Suite("Peer Model Tests")
struct PeerTests {
    
    @Test("Peer initialization")
    func testPeerInit() {
        let peer = Peer(
            id: UUID(),
            name: "laptop",
            publicKey: "peer-public-key",
            meshIP: "10.100.0.3",
            isOnline: true
        )
        
        #expect(peer.name == "laptop")
        #expect(peer.isOnline == true)
        #expect(peer.endpoints.isEmpty)
    }
}

@Suite("NetworkConfig Tests")
struct NetworkConfigTests {
    
    @Test("Config generation")
    func testConfigGeneration() {
        let generator = ConfigGenerator()
        
        let config = NetworkConfig(
            privateKey: "private-key-base64",
            publicKey: "public-key-base64",
            meshIP: "10.100.0.2",
            listenPort: 51820,
            peers: [
                PeerConfig(
                    publicKey: "peer-key",
                    allowedIPs: ["10.100.0.3/32"],
                    endpoint: "192.168.1.100:51820"
                )
            ]
        )
        
        let output = generator.generateConfig(from: config)
        
        #expect(output.contains("[Interface]"))
        #expect(output.contains("PrivateKey = private-key-base64"))
        #expect(output.contains("[Peer]"))
        #expect(output.contains("PublicKey = peer-key"))
    }
}
