import Testing
@testable import ColonyServer

@Suite("Server Configuration Tests")
struct ServerConfigTests {
    
    @Test("Default configuration")
    func testDefaultConfig() {
        let config = ServerConfig()
        
        #expect(config.natsURL == "nats://localhost:4222")
        #expect(config.database.host == "localhost")
        #expect(config.database.port == 5432)
        #expect(config.database.username == "colony")
        #expect(config.database.database == "colony")
    }
    
    @Test("Mesh network configuration")
    func testMeshNetworkConfig() {
        let config = MeshNetworkConfig.default
        
        #expect(config.subnet == "10.100.0")
        #expect(config.startIP == 2)
        #expect(config.endIP == 254)
        
        #expect(config.meshIP(at: 0) == "10.100.0.2")
        #expect(config.meshIP(at: 10) == "10.100.0.12")
        #expect(config.meshIP(at: 252) == "10.100.0.254")
        #expect(config.meshIP(at: 253) == nil) // Out of range
    }
}
