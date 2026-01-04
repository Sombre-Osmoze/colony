import ArgumentParser
import Foundation

struct Config: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "Manage Colony configuration",
        subcommands: [
            ConfigShow.self,
            ConfigSet.self,
        ],
        defaultSubcommand: ConfigShow.self
    )
}

struct ConfigShow: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "show",
        abstract: "Show current configuration"
    )
    
    func run() async throws {
        let config = loadConfig()
        
        print("Colony Configuration")
        print("────────────────────")
        print("NATS URL:      \(config["natsURL"] ?? "nats://localhost:4222")")
        print("Device Name:   \(config["deviceName"] ?? ProcessInfo.processInfo.hostName)")
        print("Interface:     \(config["interface"] ?? "colony0")")
        print("DNS Port:      \(config["dnsPort"] ?? "5353")")
        print("Socket Path:   \(config["socketPath"] ?? "/run/colony/colony.sock")")
    }
    
    private func loadConfig() -> [String: String] {
        let configPath = "\(NSHomeDirectory())/.config/colony/config.json"
        
        guard let data = FileManager.default.contents(atPath: configPath),
              let config = try? JSONDecoder().decode([String: String].self, from: data) else {
            return [:]
        }
        
        return config
    }
}

struct ConfigSet: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "set",
        abstract: "Set a configuration value"
    )
    
    @Argument(help: "Configuration key")
    var key: String
    
    @Argument(help: "Configuration value")
    var value: String
    
    func run() async throws {
        var config = loadConfig()
        config[key] = value
        try saveConfig(config)
        
        print("Set \(key) = \(value)")
    }
    
    private func loadConfig() -> [String: String] {
        let configPath = "\(NSHomeDirectory())/.config/colony/config.json"
        
        guard let data = FileManager.default.contents(atPath: configPath),
              let config = try? JSONDecoder().decode([String: String].self, from: data) else {
            return [:]
        }
        
        return config
    }
    
    private func saveConfig(_ config: [String: String]) throws {
        let configDir = "\(NSHomeDirectory())/.config/colony"
        let configPath = "\(configDir)/config.json"
        
        try FileManager.default.createDirectory(atPath: configDir, withIntermediateDirectories: true)
        
        let data = try JSONEncoder().encode(config)
        try data.write(to: URL(fileURLWithPath: configPath))
    }
}
