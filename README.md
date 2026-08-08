# LingApp

LingApp is a Flutter language-learning app with Firebase authentication,
flashcards, video captions, and music lyrics.

## Setup

1. Configure Firebase for the target platform.
2. Start the companion backend.
3. Run the app with its backend URL:

```bash
flutter run --dart-define=BACKEND_URL=http://127.0.0.1:8000
```

## Development commands

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
dart format lib test
flutter analyze
flutter test
```

The app uses structured logs via `package:logging`. Do not log credentials,
tokens, full user IDs, or response bodies.
