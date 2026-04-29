# Chicken Invaders (Flutter + Flame)

A cross-platform arcade shooter built with **Flutter** and **Flame**.

This project is designed as a production-minded game architecture showcase: deterministic gameplay systems, overlay-driven UI, automated testing, and CI workflows.

![Flutter](https://img.shields.io/badge/Flutter-3.11%2B-02569B?logo=flutter&logoColor=white)
![Flame](https://img.shields.io/badge/Flame-1.37-orange)
![Platforms](https://img.shields.io/badge/Platforms-Android%20%7C%20iOS%20%7C%20Web%20%7C%20Desktop-0A0A0A)
![Status](https://img.shields.io/badge/Status-Active%20Development-1F8B4C)

> **Important:** "Chicken Invaders" is a trademarked franchise (InterAction Studios). This repository name is for internal/dev usage only. A non-infringing product name should be used before public release.

## Demo

https://github.com/user-attachments/assets/1722be9a-90c1-424f-8559-856e3365f40d

## Why this project

- Demonstrates real-world **Flutter game engineering** beyond UI demos.
- Shows how to combine **Flame game loop systems** with **Flutter overlays** cleanly.
- Focuses on maintainability: testability, seeded randomness, modular systems, and CI.

## Gameplay Highlights

- 3 themed levels (Chicken Coop, Sky Patrol, Mothership), each with escalating waves and a boss.
- Endless mode with difficulty ramp and boss cycling.
- Player power-ups: rapid fire, multi-shot, bomb, extra life.
- Meta-progression economy: coins, permanent upgrades, and cosmetics.
- Persistent progression: level unlocks, best scores, endless leaderboard, settings.

## Engineering Highlights

- **Engine + UI split:** core gameplay in Flame, menus/HUD in Flutter via `GameWidget.overlayBuilderMap`.
- **Deterministic logic:** seeded `Random` for predictable behavior and stable tests.
- **Fixed gameplay space:** portrait-oriented, letterboxed `360x640` world for consistent tuning.
- **Modular systems:** `LevelManager`, `WaveManager`, spawn patterns, boss subclasses, and economy service.
- **Quality pipeline:** unit/widget/component tests, Maestro E2E flows, and GitHub Actions workflows.

## Tech Stack

- Flutter + Dart
- Flame (`flame`, `flame_audio`, `flame_test`)
- `shared_preferences` for local persistence
- Maestro for E2E flows
- GitHub Actions for CI

## Project Structure

```text
lib/
  app.dart
  game/
  components/
  systems/
  services/
  ui/overlays/
  models/
  utils/

test/
  components/
  systems/
  services/
  ui/
  models/

maestro/flows/
.github/workflows/
```

## Getting Started

### Install dependencies

```bash
flutter pub get
```

### Run

```bash
flutter run
flutter run -d chrome
flutter run -d macos
```

### Analyze and test

```bash
flutter analyze
flutter test
```

### E2E (Maestro)

```bash
maestro test maestro/flows/
```

### Build

```bash
flutter build apk --release
flutter build web --release
flutter build ios --release --no-codesign
```

## Roadmap

- [x] Core gameplay loop and systems scaffolding
- [x] Multi-level progression, bosses, and endless mode
- [x] Economy/store and cosmetics
- [x] Automated test suite and CI workflows
- [ ] Final art/audio polish and release branding
- [ ] Public launch package and store assets

## Author

**Abdelrahman Saed** - Lead Mobile Engineer

- Website: https://bnsaed.com
- LinkedIn: https://www.linkedin.com/in/binsaed/
- GitHub: https://github.com/binSaed

If you are from the Flutter community and want to collaborate, review architecture decisions, or discuss Flame game patterns, feel free to open an issue or connect on LinkedIn.
