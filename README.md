# Khelo

Multi-sport venue booking, team finder and player finder for Karachi.
Built with Flutter, Firebase, flutter_bloc and Clean Architecture.

**Branch to review:** `feature/semester-project`

## What it does
- **Players** browse venues, book and cancel slots, create teams, apply to
  teams, publish a free-agent profile and answer invites.
- **Owners** manage venues and courts, and view or cancel bookings.

## Tech stack
Flutter 3.44.1, Cloud Firestore, Firebase Auth, flutter_bloc, get_it, fpdart

## How to run
```
flutter pub get
flutter run
flutter analyze
flutter test
```

## Firebase setup
The app is configured for the project `khelo-2e7d2`. To use another project:
1. Enable Email/Password authentication and Cloud Firestore.
2. Run `flutterfire configure`.
3. Publish `firestore.rules` in the Firebase console.
4. Add the `sports` documents listed in `lib/core/seed/seed_data.dart`
   (the rules block app writes to this collection).

## Architecture
The code is organised by feature, each split into domain, data and
presentation layers. The domain layer holds entities, repository contracts
and use cases, with no Flutter or Firebase imports. The data layer implements
those contracts with Firestore and converts exceptions into failures. The
presentation layer uses Blocs and Cubits, with dependencies wired through
get_it. Booking a slot, accepting an applicant and accepting an invite run in
Firestore transactions, backed by security rules.