# iOS development and signing

## Toolchain

Use Flutter **3.50.1** with Dart **3.14.0**. iOS development requires macOS and Xcode; CI uses **Xcode 27.2** and the iPhoneOS SDK 27 or newer. The deployment target is **iOS 15.0**.

The project uses Swift Package Manager for Flutter plugins and the UIScene lifecycle. Open `ios/Runner.xcworkspace` in Xcode and select the shared **Runner** scheme.

## Build configurations

There are no iOS flavors. The Runner scheme uses these configurations:

| Xcode action         | Configuration | Flutter command               |
| -------------------- | ------------- | ----------------------------- |
| Run / Test / Analyze | Debug         | `flutter run`                 |
| Profile              | Profile       | `flutter run --profile`       |
| Archive              | Release       | `flutter build ios --release` |

Every configuration uses the bundle identifier `io.scelus.dienstplan`. Local development, TestFlight, and App Store builds therefore use the same app identity; there is no separately installable iOS development app. Android continues to use its own `dev` and `prod` flavors.

Run iOS commands without `--flavor`.

## Local development

From the repository root:

```bash
flutter pub get --enforce-lockfile
open ios/Runner.xcworkspace
flutter run
```

Select an iOS simulator or connected iPhone when prompted. If several platforms are available, use `flutter devices` and pass the chosen device ID with `flutter run -d <device-id>`.

For a simulator build without launching:

```bash
flutter build ios --simulator --debug
```

For a connected iPhone, configure your development team and development provisioning in Xcode under **Runner → Signing & Capabilities**. The project keeps automatic signing for local development; do not copy CI's manual signing patches into the project.

To assess performance on a physical iPhone:

```bash
flutter run --profile
```

To compile a release without a signing identity:

```bash
flutter build ios --release --no-codesign
```

An unsigned build verifies compilation but cannot be installed on a physical iPhone. Check startup and background/foreground transitions on an actual running build as well.

## CI and distribution

The [CI workflow](../.github/workflows/lint.yml) builds Runner in Release mode without signing. It verifies Xcode and the iPhoneOS SDK before compiling.

The [iOS release workflow](../.github/workflows/ios-release.yml) performs these steps:

1. Install the distribution certificate and provisioning profile in a temporary keychain.
2. Build the Flutter app without signing.
3. Patch the checkout's Release signing settings for the configured team and profile.
4. Archive Runner and export the IPA using the `app-store-connect` export method.
5. Upload the IPA to App Store Connect and remove temporary signing files.

The distribution workflow publishes a build when triggered. Use the unsigned CI build for compilation checks; starting the release workflow is a separate distribution action.

Keep the bundle identifier, entitlements, team, certificate, and provisioning profile aligned. Signing credentials belong in the configured GitHub secrets and the local macOS keychain, never in the repository.
