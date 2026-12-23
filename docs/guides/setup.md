# Setup

## Toolchain

| Tool | Version |
|---|---|
| Flutter (via FVM, `.fvmrc`) | 3.50.2 |
| Dart | 3.14.2 |
| Android Studio | 2024.3 |
| Java | 17.0.12 LTS |
| Xcode | 26.4 |
| CocoaPods | 1.16.2 |

## First run

| # | Command | Purpose |
|---|---|---|
| 1 | `git clone --recurse-submodules https://github.com/DAMHONGDUC/dutuku_e_commerce.git` | Clone with the design-system submodule |
| 2 | `fvm install` | Install the pinned Flutter |
| 3 | `make setup` | Clean, submodules on their branch, pub get, localizations |
| 4 | `fvm flutter run` | Run the app |

Rerun step 3 after every `git pull`.

## Commands

`make help` lists every command and its options.

| Step | Command |
|---|---|
| Blank config files, once per machine | `make setup-env`, then fill `env_assets/dev/` and `env_assets/prod/` |
| Name what is still missing | `make check-env` |
| Run in debug | `make run-dev` |

## iOS release

Lanes come from `packages/script-tools/flutter/fastlane/Fastfile`; `ios/fastlane/Fastfile` only declares team `WNG5UWNJ6H` and bundle id `app.dd.tuku.shop`.

| Step | Command |
|---|---|
| Credentials (once per machine) | `make setup-env`, then fill `env_assets/fastlane/fastlane.env` |
| Distribution certificate (once per team) | `cd ios && bundle exec fastlane certificates` |
| Check without building | `cd ios && bundle exec fastlane preflight flavor:dev` |
| Release | `make release-ios-dev NOTE="..."`, then commit the bumped `pubspec.yaml` |
