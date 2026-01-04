import ArgumentParser
import ColonyCore

@main
struct ColonyCLI: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "colony",
        abstract: "Colony mesh network CLI",
        version: "0.1.0",
        subcommands: [
            Connect.self,
            Disconnect.self,
            Status.self,
            Peers.self,
            Config.self,
        ],
        defaultSubcommand: Status.self
    )
}
