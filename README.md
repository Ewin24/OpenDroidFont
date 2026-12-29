# OpenDroidFont

Open source fonts for the whole phone, without root. It starts with Xiaomi, Redmi and POCO, through theme packages (`.mtz`) that the user applies in the Themes app.

**Status: 0.1.0, phase 0 probe.** This is a test tool, not the final app. It finds out whether a package built on the phone can be applied, detected and reverted on real devices; V1 depends on that answer. It has automated tests but has not run on a physical phone yet.

## What it does

- Shows the phone model, ROM market, region and Themes version.
- Builds a `.mtz` from a bundled or chosen TTF or OTF font, static or variable, and saves it to Downloads.
- Guides the import in Themes and explains how to go back to the default font.
- Checks whether the font is applied or was reverted, and asks the tester what Settings shows.
- Prepares a report to copy. Nothing is sent: the app has no internet permission.

It never bypasses Xiaomi's authorization. If Xiaomi rejects a package, the app says so and offers legitimate things to try.

## Requirements

| To | You need |
| --- | --- |
| Create a package | Android 10 or later |
| Apply it | A Xiaomi, Redmi or POCO phone with the Themes app |
| Build the app | Flutter 3.44, JDK 17 or later, Android SDK 36 |

## Build

```sh
flutter pub get
flutter build apk --release --target-platform android-arm64
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`. Release builds are signed with the debug key until a release key exists, so they are for testing only.

## Run the phase 0 test

1. First apply a ready-made package from the [reference project](https://github.com/zhangswings/hyperos-font-mtz/releases). If that fails, the phone is the limit, not our package.
2. Install the APK, create a package, follow the steps in Themes and return to the app.
3. Answer what Settings shows. This is compared with the automatic detection.
4. Copy the report. Check again after 24 hours and after 7 days, then go back to the default font.
5. Repeat with and without a Xiaomi account, and with the static and the variable font.

Phase 0 passes when it works on 3 of 5 Xiaomi phones, at least 2 of them with a global ROM.

## Develop

```sh
flutter test
flutter analyze
dart run pigeon --input pigeons/native_api.dart   # after editing the bridge
flutter gen-l10n                                  # after editing lib/l10n/*.arb
```

| Path | Contents |
| --- | --- |
| `lib/src/font_metadata.dart` | Font parser for untrusted files |
| `lib/src/mtz_package.dart` | `.mtz` builder |
| `lib/src/device_rules.dart` | Xiaomi, ROM and region rules |
| `lib/src/probe_session.dart` | Applied and reverted detection, saved session, report |
| `lib/src/probe_page.dart` | The only screen |
| `pigeons/native_api.dart` | Contract between Dart and Kotlin |
| `android/app/src/main/kotlin/` | Native side: device data, previews, Downloads, Themes |
| `docs/requirements.md` | Product requirements, in Spanish |
| `odd/tasks/` | Progress of each phase |

## Versions

Versions follow [Semantic Versioning](https://semver.org) and are listed in [CHANGELOG.md](CHANGELOG.md). To release, update `version` in `pubspec.yaml` (raise the build number after `+` every time), add the changelog entry and tag the commit as `vX.Y.Z`.

Commits use `<gitmoji> <type>(<scope>): <subject>`, for example `✨ feat(mtz): build Xiaomi font theme packages`.

## Contribute

Reports from real phones, code and translations are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License and disclaimer

Copyright 2026 Edwin Trigos and contributors. The code is under the [Apache License 2.0](LICENSE): you may use, change and share it, also commercially, if you keep the notices.

The software is provided "as is", without warranties. Changing the system font is at your own risk; sections 7 and 8 of the license limit the liability of the authors. You are responsible for having the right to use the fonts you import.

This project is independent. It is not affiliated with or endorsed by Xiaomi, Google or the authors of the fonts.

The bundled fonts, Comfortaa and Pacifico, are under the SIL Open Font License 1.1; see `assets/fonts/`. The `.mtz` layout was learned from [hyperos-font-mtz](https://github.com/zhangswings/hyperos-font-mtz) (MIT).
