# Hikari Proto

Protocol Buffer definitions for the **Hikari Media Library** — a fully free and open-source personal media library and streaming suite with custom DRM protection, granular permissions, and multi-device streaming support.

## Overview

This repository contains the Protocol Buffer (protobuf) definitions for Hikari's microservices architecture. The API contracts are defined here and compiled to support multiple programming languages (Go, Rust, TypeScript, Dart, etc.). These definitions ensure type-safe, language-agnostic communication between services.

### Project Structure

```raw
proto/org/hikari/
├── auth/v1/              # Authentication & credentials
├── users/v1/             # User & group management
├── media/v1/             # Movies, series, music, collections
├── storage/v1/           # File storage & location management (Local, NFS, S3)
├── streaming/v1/         # HLS streaming, custom DRM, playback sessions
├── permissions/v1/       # Granular access control & streaming constraints
├── analytics/v1/         # Playback tracking & system metrics
├── jobs/v1/              # Background job definitions (transcoding, Photo DNA)
├── worker/v1/            # Worker/agent management
├── metadata/v1/          # Third-party metadata providers (TMDB, TVDB, IMDb)
├── notifications/v1/     # Multi-channel notifications (Push, Email, Webhooks)
├── search/v1/            # Full-text search with faceting
└── common/v1/            # Shared types & utilities
```

## Services

### Core Services

- **AuthService** (`auth/v1/service.proto`)
  - User registration and login.
  - JWT token generation and refresh.
  - Multifactor authentication (TOTP, backup codes).
  - Device management & whitelisting.
  - Token validation for other services.

- **UsersService** (`users/v1/service.proto`)
  - User profiles and settings.
  - Group/family management.
  - Permission inheritance & delegation.

- **MediaService** (`media/v1/service.proto`)
  - Movies, series, seasons, episodes.
  - Music (artists, albums, tracks).
  - Collections (user-defined playlists).
  - Browse, filter, and metadata queries.

- **StorageService** (`storage/v1/service.proto`)
  - Multi-location file storage (Local, NFS, S3).
  - File discovery & synchronization.
  - Checksum validation & integrity verification.
  - Storage location health monitoring.

- **StreamingService** (`streaming/v1/service.proto`)
  - HLS manifest generation.
  - Custom DRM: **HikariAuthToken** + **Segmented** encryption.
  - Session lease management (heartbeat-based).
  - Quality negotiation (240p to 4K).
  - Download support (MKV format with segment decryption).

- **PermissionsService** (`permissions/v1/service.proto`)
  - Granular access control.
  - Streaming constraints:
    - Quality tier limits (480p, 720p, 1080p, 4K).
    - Device type whitelisting (Web, iOS, Android, TV, etc.).
    - Network restrictions (home-only, SSID, IP ranges).
    - Concurrent stream limits.
    - Download quotas.

- **JobsService** (`jobs/v1/service.proto`)
  - Background job submission & monitoring.
  - Transcoding & quality ladder generation.
  - Metadata extraction from files.
  - Thumbnail & poster generation.
  - Library scanning & indexing.
  - **Photo DNA queries** for CSAM detection.
  - Clean-up & archival operations.

- **AnalyticsService** (`analytics/v1/service.proto`)
  - Playback tracking & resume points.
  - Watch history & statistics.
  - System metrics & component health.

- **WorkerService** (`worker/v1/service.proto`)
  - Worker registration & discovery.
  - Job scheduling & assignment.
  - Worker heartbeat & health monitoring.

- **MetadataService** (`metadata/v1/service.proto`)
  - Third-party metadata provider integration (TMDB, TVDB, IMDb).
  - Metadata enrichment & mapping.
  - Provider-specific configuration.

- **NotificationsService** (`notifications/v1/service.proto`)
  - Multi-channel support (Push, Email, Webhooks).
  - Notification templates & localization.
  - Delivery tracking & retry logic.

- **SearchService** (`search/v1/service.proto`)
  - Full-text search across media library.
  - Faceted search & filtering.
  - Real-time indexing.

## Quick Start

### Prerequisites

- [Buf](https://buf.build/docs/installation) (Protocol Buffer manager & code generator)
- Go 1.21+ (optional, only if generating Go code locally)
- Rust 1.70+ (optional, only if generating Rust code locally)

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

# Format proto Ifiles
make format

# Generate code (Go + gRPC)
make generate

# Clean generated files
make clean
```

#### Generated Code

After running `make generate`, code is generated in the `gen/` directory by language:

```raw
gen/
├── go/          # Go (Connect-RPC stubs) - 43 files
├── rust/        # Rust (Prost + Tonic) - 25 files
├── ts/          # TypeScript (Connect-ES) - 55 files
└── dart/        # Dart (Protobuf) - 141 files
```

Each language includes:

- **Protocol buffer serialization** (encoding/decoding)
- **Service stubs** (RPC method definitions)
- **Client libraries** (for calling services)
- **Server implementations** (interface/trait for service handlers)

### Language Support

Code is automatically generated for multiple languages via `buf generate`:

- **Go** (`gen/go/`) — Connect-RPC stubs (43 files) — for backend microservices
- **Rust** (`gen/rust/`) — Prost + Tonic (25 files) — for performant gRPC services
- **TypeScript** (`gen/ts/`) — Connect-ES (55 files) — for web frontend & Node.js
- **Dart** (`gen/dart/`) — Protobuf (141 files) — for Flutter mobile apps

To add support for additional languages, update `buf.gen.yaml`.

## Proto File Organization

### Common Types (`common/v1/`)

- `identifiers.proto` — Standardized ID types (UUID, UserId, MediaId, etc.)
- `pagination.proto` — Pagination request/response patterns
- `sort.proto` — Sorting specifications
- `common.proto` — Shared enums & messages (Error codes, ClientInfo, etc.)

### Feature-Specific Protos

Each service directory contains:

- `service.proto` — gRPC service definition & request/response messages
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

# Check for breaking changes (ensures backward compatibility)
make breaking
```

### Code Generation

```bash
# Regenerate code for all languages
make generate

# Format proto files according to style guide
make format
```

### Contributing

When modifying proto files:

1. Ensure lint passes: `make lint`
2. Check for breaking changes: `make breaking`
3. Format code: `make format`
4. Regenerate code: `make generate`
5. Commit changes with descriptive messages

### Adding New Services

To add a new service:

1. Create `proto/org/hikari/{service}/v1/` directory
2. Define `service.proto` with gRPC service definition
3. Define supporting proto files (messages, enums)
4. Run `make generate` to create stubs for all languages
5. Implement the service in the appropriate language
6. Push generated code to respective service repositories

## Licence

This project is licensed under the **GNU Lesser General Public Licence v3.0** (LGPLv3).

See [LICENCE.md](LICENCE.md) for details.

## Authors

- Clifton Toaster Reid (<clifton.toaster.reid@proton.me>)
