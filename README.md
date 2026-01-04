# Colony

A cross-platform WireGuard mesh network manager written in Swift.

## Overview

Colony provides automatic peer discovery and management for WireGuard mesh networks. It uses NATS for real-time coordination and PostgreSQL for persistence.

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                   Coordination Server                        │
│  PostgreSQL + NATS + Swift Server                           │
└──────────────────────────┬──────────────────────────────────┘
                           │
                      NATS (TLS)
                           │
         ┌─────────────────┴─────────────────┐
         │                                   │
         ▼                                   ▼
┌─────────────────────┐           ┌─────────────────────┐
│       Linux         │◄─────────►│       Linux         │
│   (GTK/Qt/CLI)      │  WireGuard│   (GTK/Qt/CLI)      │
└─────────────────────┘           └─────────────────────┘
```

## Components

| Component | Binary | Description |
|-----------|--------|-------------|
| ColonyCore | Library | Shared models, NATS client, WireGuard config |
| ColonyServer | `colony-server` | Coordination server |
| ColonyDaemon | `colony-daemon` | Linux background service |
| ColonyCLI | `colony` | Command-line interface |
| ColonyGTK | `colony-gtk` | GNOME system tray app |
| ColonyQt | `colony-qt` | KDE system tray app |

## Requirements

### Server
- PostgreSQL 18
- NATS Server
- Swift 6.1+

### Linux Client
- Swift 6.1+
- WireGuard tools (`wg`, `wg-quick`)
- GTK3 + libappindicator3 (for GNOME tray)
- Qt6 (for KDE tray)

## Quick Start

### 1. Start Infrastructure

```bash
cd Resources/Docker
docker compose up -d
```

### 2. Build

```bash
swift build
```

### 3. Run Server

```bash
swift run colony-server
```

### 4. Run Client

```bash
# Start daemon (requires root for WireGuard)
sudo swift run colony-daemon

# Use CLI
swift run colony status
swift run colony peers
```

## Configuration

### Server Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `NATS_URL` | `nats://localhost:4222` | NATS server URL |
| `POSTGRES_HOST` | `localhost` | PostgreSQL host |
| `POSTGRES_PORT` | `5432` | PostgreSQL port |
| `POSTGRES_USER` | `colony` | PostgreSQL username |
| `POSTGRES_PASSWORD` | `colony` | PostgreSQL password |
| `POSTGRES_DB` | `colony` | PostgreSQL database |

### Client Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `COLONY_NATS_URL` | `nats://localhost:4222` | NATS server URL |
| `COLONY_DEVICE_NAME` | hostname | Device name in mesh |
| `COLONY_INTERFACE` | `colony0` | WireGuard interface name |
| `COLONY_DNS_PORT` | `5353` | Local DNS server port |
| `COLONY_SOCKET` | `/run/colony/colony.sock` | IPC socket path |

## CLI Usage

```bash
# Show status
colony status

# List peers
colony peers
colony peers --online
colony peers --json

# Connect/disconnect
colony connect
colony disconnect

# Configuration
colony config show
colony config set natsURL nats://server:4222
```

## Mesh Network

- IP Range: `10.100.0.0/24`
- Available IPs: `10.100.0.2` - `10.100.0.254` (253 devices)
- WireGuard Port: `51820`

## Project Structure

```
colony/
├── Package.swift
├── Sources/
│   ├── ColonyCore/          # Shared library
│   ├── ColonyServer/        # Coordination server
│   ├── ColonyDaemon/        # Linux daemon
│   ├── ColonyCLI/           # CLI tool
│   ├── ColonyGTK/           # GNOME tray app
│   └── ColonyQt/            # KDE tray app
├── Tests/
├── Resources/
│   ├── Docker/              # docker-compose.yml
│   ├── Migrations/          # SQL migrations
│   └── Linux/               # systemd, .desktop files
└── Docs/
```

## License

[To be determined]
