# Paramedic Triage Intake App

Offline-first Flutter application for emergency medical field paramedics. Logs critical patient triage data instantly with guaranteed local persistence and automatic background sync when connectivity is restored.

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Presentation Layer                        │
│  TriageFormScreen · Riverpod Providers · Validators        │
└─────────────────────────┬───────────────────────────────────┘
                          │
┌─────────────────────────▼───────────────────────────────────┐
│                     Domain Layer                             │
│  TriageRecord · TriageRepository (interface) · Models        │
└─────────────────────────┬───────────────────────────────────┘
                          │
┌─────────────────────────▼───────────────────────────────────┐
│                      Data Layer                              │
│  Hive (local) · Mock API (remote) · SyncService · Connectivity│
└─────────────────────────────────────────────────────────────┘
```

### Offline-First Flow

1. **Submit** — Form data is **always** persisted to Hive first (write-ahead log pattern).
2. **Online** — `SyncService` drains the outbox in the background (non-blocking UI).
3. **Offline** — User sees confirmation: *"Saved locally — will sync when connection is restored"*. No error screen.
4. **Reconnect** — `connectivity_plus` listener triggers automatic batch upload.
5. **App Resume** — `WidgetsBindingObserver` re-triggers sync on foreground.

### Mock API

`MockTriageRemoteDataSource` simulates `POST /api/v1/triage`:
- **2-second** artificial latency
- **30%** random failure rate (records marked `failed`, retried on next sync cycle)

## Tech Stack

| Concern | Library |
|---------|---------|
| State Management | `flutter_riverpod` |
| Local Persistence | `hive` + `hive_flutter` |
| Connectivity | `connectivity_plus` |
| IDs | `uuid` |

## Getting Started

```bash
flutter pub get
flutter run
```

## Running Tests

```bash
flutter test
```

Unit tests cover:
- Form validation rules
- `TriageRecord` serialization and business logic
- Offline submission (local persistence without network)
- Sync queue processing, failure handling, and connectivity restoration
- Mock API delay and failure simulation

## Project Structure

```
lib/
├── core/           # Theme, constants
├── domain/         # Models, repository interfaces
├── data/           # Hive, mock API, sync engine
├── presentation/   # UI, providers, validators
└── main.dart       # App entry + lifecycle observer
```

## Form Fields

| Field | Type | Validation |
|-------|------|------------|
| Patient Name | String | Required, min 2 chars |
| Condition Description | String | Required, min 5 chars |
| Priority Level | Integer 1–5 | Required; P1/P2 hazard-coded |
| Status | Enum | Pending / In-Transit |

## License

MIT — see [LICENSE](LICENSE).
