// swift-tools-version: 6.1

import PackageDescription

let package = Package(
    name: "Colony",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        // Libraries
        .library(name: "ColonyCore", targets: ["ColonyCore"]),
        
        // Executables
        .executable(name: "colony-server", targets: ["ColonyServer"]),
        .executable(name: "colony-daemon", targets: ["ColonyDaemon"]),
        .executable(name: "colony", targets: ["ColonyCLI"]),
        .executable(name: "colony-gtk", targets: ["ColonyGTK"]),
        .executable(name: "colony-qt", targets: ["ColonyQt"]),
    ],
    dependencies: [
        // NATS client
        .package(url: "https://github.com/nats-io/nats.swift", from: "0.1.0"),
        
        // PostgreSQL client
        .package(url: "https://github.com/vapor/postgres-nio", from: "1.19.0"),
        
        // CLI argument parser
        .package(url: "https://github.com/apple/swift-argument-parser", from: "1.3.0"),
        
        // MessagePack binary serialization
        .package(url: "https://github.com/hirotakan/MessagePacker", from: "0.4.0"),
    ],
    targets: [
        // MARK: - Core Library
        .target(
            name: "ColonyCore",
            dependencies: [
                .product(name: "Nats", package: "nats.swift"),
                .product(name: "MessagePacker", package: "MessagePacker"),
            ]
        ),
        
        // MARK: - Server
        .executableTarget(
            name: "ColonyServer",
            dependencies: [
                "ColonyCore",
                .product(name: "PostgresNIO", package: "postgres-nio"),
            ]
        ),
        
        // MARK: - Linux Daemon
        .executableTarget(
            name: "ColonyDaemon",
            dependencies: [
                "ColonyCore",
            ]
        ),
        
        // MARK: - CLI
        .executableTarget(
            name: "ColonyCLI",
            dependencies: [
                "ColonyCore",
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
            ]
        ),
        
        // MARK: - GTK Tray (GNOME)
        .executableTarget(
            name: "ColonyGTK",
            dependencies: [
                "ColonyCore",
            ],
            linkerSettings: [
                .linkedLibrary("gtk-3"),
                .linkedLibrary("appindicator3"),
            ]
        ),
        
        // MARK: - Qt Tray (KDE)
        .executableTarget(
            name: "ColonyQt",
            dependencies: [
                "ColonyCore",
            ]
        ),
        
        // MARK: - Tests
        .testTarget(
            name: "ColonyCoreTests",
            dependencies: ["ColonyCore"]
        ),
        .testTarget(
            name: "ColonyServerTests",
            dependencies: ["ColonyServer"]
        ),
    ]
)
