# Colony Project Agents

## Project Context

Colony is a cross-platform WireGuard mesh network manager written in Swift. It provides automatic peer discovery, DNS resolution for peer names, and real-time synchronization via NATS messaging.

### Tech Stack
- **Language**: Swift 6.1
- **Messaging**: NATS (nats.swift)
- **Database**: PostgreSQL 18
- **Serialization**: MessagePack
- **VPN**: WireGuard

### Architecture
- `ColonyCore` - Shared library (models, NATS, WireGuard, DNS)
- `ColonyServer` - Coordination server
- `ColonyDaemon` - Linux background service
- `ColonyCLI` - Command-line interface
- `ColonyGTK` - GNOME system tray app
- `ColonyQt` - KDE system tray app

## Coding Guidelines

### Swift Style
- Use Swift 6 concurrency (async/await, actors)
- Prefer `Sendable` types for thread safety
- Use `Codable` for serialization
- Follow Swift API Design Guidelines

### File Organization
- One type per file when possible
- Group related types in directories
- Keep models in `Models/` directory
- Keep services in `Services/` directory

### Error Handling
- Define specific error enums per module
- Use `throws` for recoverable errors
- Log errors before propagating

### Testing
- Use Swift Testing framework (`@Test`, `@Suite`)
- Name tests descriptively
- Test both success and failure cases

## Common Tasks

### Building
```bash
swift build
swift build -c release
```

### Testing
```bash
swift test
swift test --filter ColonyCoreTests
```

### Running
```bash
# Start infrastructure
cd Resources/Docker && docker compose up -d

# Run server
swift run colony-server

# Run daemon (requires root)
sudo swift run colony-daemon

# CLI
swift run colony status
swift run colony peers
```

### Adding a New NATS Message Type
1. Add message struct to `Sources/ColonyCore/NATS/Messages.swift`
2. Add subject constant to `Sources/ColonyCore/NATS/Subjects.swift`
3. Add handler in server's `NATSHandler.swift`
4. Add client method if needed

### Adding a New CLI Command
1. Create command file in `Sources/ColonyCLI/Commands/`
2. Add to subcommands in `Sources/ColonyCLI/main.swift`
3. Implement `AsyncParsableCommand`

## Key Files

| Purpose | Location |
|---------|----------|
| Package manifest | `Package.swift` |
| Core models | `Sources/ColonyCore/Models/` |
| NATS messages | `Sources/ColonyCore/NATS/Messages.swift` |
| Server entry | `Sources/ColonyServer/main.swift` |
| DB schema | `Resources/Migrations/001_initial.sql` |
| Docker setup | `Resources/Docker/docker-compose.yml` |
