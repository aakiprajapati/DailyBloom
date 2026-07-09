# daily_bloom

A new Flutter project.

# Daily Bloom

A mobile wellness app for daily quotes, built with Flutter.

## What it does

Daily Bloom delivers short daily quotes to users based on categories they pick during onboarding (Motivation, Mindfulness, Love, Stoicism, Healing, Humor). Each quote can include a background image and narrated audio. Users can save favorites, track a daily streak, and play a lightweight quiz game ("Quote Quest") based on published quotes.

An Admin panel (accessible via a separate login) lets content managers add, edit, and publish/unpublish quotes, manage authors and categories, and control what appears in the user-facing feed.

## Core features

- Splash screen with animated intro
- Sign up / log in flow with form validation
- Preference picker (minimum 3 categories required)
- Home feed mixing preferred + "wildcard" discovery quotes
- Quote detail screen with real audio playback (play/pause, seek, live progress)
- Favorites/collections
- Game mode with XP, streaks, and levels
- Profile screen with editable preferences and logout
- Admin CRUD for quotes, authors, and categories

## Tech stack

- Flutter / Dart
- `audioplayers` for narration playback
- In-memory mock data (no backend yet — data resets on app restart)

## Status

Functional prototype. Real audio wired in for a subset of quotes; remaining quotes marked with placeholder audio via the Admin panel toggle. Persistence (e.g. Firebase/Firestore) is planned as a future improvement.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
