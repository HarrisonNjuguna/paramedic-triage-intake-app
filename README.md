# Paramedic Triage Intake App

A Flutter app for logging patient triage records in the field. Built for the scenario where a paramedic needs to enter a patient's condition and priority level *right now*, regardless of whether their phone has signal.

The core idea: submissions never fail because of the network. Everything gets written to disk first, and syncing to the server happens quietly in the background whenever a connection is available.

## How the offline flow actually works

1. Paramedic fills out the form and hits submit.
2. The record is saved to Hive immediately, before anything touches the network. This happens whether you're online or not it's the same code path either way.
3. If there's a connection, the sync service kicks off a background push right away and the UI shows a "synced" confirmation once it lands.
4. If there's no connection, the user just sees "saved locally, will sync later" no error dialogs, no retry buttons, nothing blocking them from moving to the next patient.
5. A connectivity listener sits in the background the whole time. The instant the phone picks up signal again, it drains whatever's sitting in the local queue and pushes it up, oldest first.
6. If the app gets backgrounded and reopened, it catches the resume event and triggers a sync check too, in case connectivity changed while the app was minimized and the stream missed it.

## Mocking the backend

There's no real server for this `POST /api/v1/triage` is faked in `MockTriageRemoteDataSource`. It waits 2 seconds to simulate a real network round-trip, then randomly throws about 30% of the time to simulate flaky field conditions. That's the mechanism that actually proves the sync queue and retry logic work, since I don't have a live endpoint to test against.

## Project layout

```
lib/
  core/            theme + constants
  domain/          TriageRecord model, repository interfaces
  data/            Hive data source, mock remote API, sync worker, connectivity service
  presentation/    the form screen, Riverpod providers, validators
```

## Form fields

- **Patient Name** — required, 2+ characters
- **Condition Description** — required, 5+ characters (enough to force at least a real description, not just "hurt")
- **Priority Level** — 1 to 5, has to be picked, no default. 1 and 2 trigger a red/orange hazard banner since those are the life-threatening cases that shouldn't get lost in a list
- **Status** — Pending or In-Transit

## Running it

```bash
flutter pub get
flutter run
```

## Tests

```bash
flutter test
```

Covers form validation, the repository's save-then-sync logic, and the sync worker itself online upload, offline skip, retry-on-failure, and auto-resume when connectivity comes back. Also a couple of tests just checking the mock API actually delays and actually fails at the rate it's supposed to.

