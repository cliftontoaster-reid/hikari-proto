# Hikari Proto

Protocol Buffer definitions for the **Hikari Media Library** - a fully free and open source personal media library and streaming suite.

## Overview

This repository contains the Protocol Buffer (protobuf) definitions for Hikari's microservices architecture. The API contracts are defined here and compiled to support multiple programming languages (Go, Java, C#, etc.).

### Project Structure

```
proto/org/hikari/
├── auth/v1/              # Authentication & credentials
├── users/v1/             # User & group management
├── media/v1/             # Media metadata & collections
├── storage/v1/           # File storage & location management
├── analytics/v1/         # Playback tracking & system metrics
├── jobs/v1/              # Background job definitions
├── worker/v1/            # Worker/agent management
├── permissions/v1/       # Permission & access control
├── streaming/v1/         # Streaming protocol definitions (WIP)
└── common/v1/            # Shared types & utilities
```

## Services

### Core Services

- **AuthService** (`auth/v1/service.proto`)
  - User registration, login, token refresh
  - Multi-factor authentication (MFA)
  - Device management

- **UsersService** (`users/v1/service.proto`)
  - User profiles, settings
  - Group/collection management

- **MediaService** (`media/v1/service.proto`)
  - Media browsing & search
  - Series, seasons, episodes
  - Music (artists, albums, tracks)
  - Collections (user-defined playlists)

- **StorageService** (`storage/v1/service.proto`)
  - Storage location management (Local, NFS, S3)
  - File record metadata
  - File validation & checksums
  - Location synchronization & discovery

- **JobsService** (`jobs/v1/service.proto`)
  - Job submission and management
  - Background tasks:
    - Transcoding
    - Metadata extraction
    - Thumbnail generation
    - Library scanning
    - Integrity verification
    - **Photo DNA queries & CSAM detection**
    - Cleanup operations

- **AnalyticsService** (`analytics/v1/service.proto`)
  - Playback tracking & progress
  - System metrics & component health

- **WorkerService** (`worker/v1/service.proto`)
  - Worker registration & heartbeat
  - Job scheduling & assignment
  - Worker status monitoring

## Quick Start

### Prerequisites

- [Buf](https://buf.build/docs/installation) (Protocol Buffer code generator)
- Go 1.21+ (for Go code generation)

### Installation

```bash
# Clone the repository
git clone https://github.com/HikariOSS/hikari-proto.git
cd hikari-proto

# Install dependencies (if using Buf locally)
buf mod update proto
```

### Building & Code Generation

This project uses `make` for common tasks:

```bash
# List all available commands
make help

# Lint all proto files
make lint

# Format proto files
make format

# Generate code (Go + gRPC)
make generate

# Clean generated files
make clean
```

#### Generated Code

After running `make generate`, code is generated in the `gen/` directory:

```
gen/org/hikari/
├── {service}/v1/
│   ├── *.pb.go              # Protocol buffer serialization
│   └── v1connect/           # Connect RPC stubs
```

### Language Support

The following languages are currently supported via code generation:

- **Go** (`github.com/HikariOSS/hikari-proto/proto/gen/go/org/hikari/...`)
- **Java** (configured in `buf.gen.yaml`)
- **C#** (configured in `buf.gen.yaml`)

To add support for additional languages, update `buf.gen.yaml`.

## Proto File Organization

### Common Types (`common/v1/`)

- `identifiers.proto` - Standardized ID types (UUID, UserId, MediaId, etc.)
- `pagination.proto` - Pagination request/response patterns
- `sort.proto` - Sorting specifications
- `common.proto` - Shared enums & messages (Error codes, ClientInfo, etc.)

### Feature-Specific Protos

Each service directory contains:
- `service.proto` - gRPC service definition & request/response messages
- Feature-specific proto files (e.g., `user.proto`, `file.proto`, `media.proto`)

## Photo DNA & CSAM Detection

The Jobs service includes support for **Photo DNA queries** for content safety:

```protobuf
SubmitPhotoDnaQueryJobRequest {
  query_type: MATCH | REPORT | BULK_SCAN
  match_threshold: 0.0-1.0  # Similarity score
  check_against_database: true  # Check against known CSAM
}

PhotoDnaQueryResult {
  status: "clean" | "flagged" | "suspicious"
  matches: [...]  # List of matches with similarity scores
}
```

This enables:
- Detection of known CSAM (Child Sexual Abuse Material) hashes
- Content matching and deduplication
- Library-wide integrity scanning
- User-defined safety policies

## Development

### Linting & Validation

```bash
# Lint for style violations
make lint

# Check for breaking changes
make breaking
```

### Running Tests

```bash
# Run all validation tests
make test
```

### Contributing

When modifying proto files:

1. Ensure lint passes: `make lint`
2. Format code: `make format`
3. Regenerate code: `make generate`
4. Commit changes with descriptive messages

## License

This project is licensed under the **GNU Lesser General Public License v3.0** (LGPLv3).

See [LICENCE.md](LICENCE.md) for details.

## Authors

- Clifton Toaster Reid (clifton.toaster.reid@proton.me)

## Links

- **GitHub**: https://github.com/HikariOSS/hikari-proto
- **Main Project**: https://github.com/HikariOSS/hikari
- **Documentation**: https://hikari.example.com/docs
