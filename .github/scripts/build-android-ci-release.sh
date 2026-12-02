#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$repo_root"
bundletool="${1:?Pass the bundletool JAR path}"
keystore="$repo_root/android/app/keystore.jks"
if [[ -e "$keystore" || -L "$keystore" ]]; then
  printf 'CI release build failed (reason=existing_keystore, path=%s)\n' "$keystore" >&2
  exit 1
fi
key_dir="$(mktemp -d)"
owns_keystore=false
cleanup() {
  if [[ "$owns_keystore" == true ]]; then
    rm -f "$keystore"
  fi
  rm -rf "$key_dir"
}
trap cleanup EXIT
keytool -genkeypair -keystore "$key_dir/ci.jks" -storepass android -keypass android \
  -alias ci -keyalg RSA -keysize 2048 -validity 1 -dname 'CN=Android CI Test'
if ! ln -s "$key_dir/ci.jks" "$keystore"; then
  printf 'CI release build failed (reason=signing_path_already_acquired, path=%s)\n' "$keystore" >&2
  exit 1
fi
owns_keystore=true
ANDROID_KEYSTORE_BASE64="$(base64 < "$keystore" | tr -d '\n')"
export ANDROID_KEYSTORE_BASE64
export ANDROID_KEYSTORE_PASSWORD=android ANDROID_KEY_ALIAS=ci ANDROID_KEY_PASSWORD=android
export SENTRY_UPLOAD=false
unset SENTRY_AUTH_TOKEN

rm -rf build/ci-release build/app/outputs/mapping/prodRelease
mkdir -p build/ci-release
flutter build apk --flavor prod --release --no-pub --build-number=1
cp build/app/outputs/flutter-apk/app-prod-release.apk build/ci-release/app-prod-release.apk
python3 .github/scripts/archive_android_symbols.py \
  build/ci-release/app-prod-release.apk build/ci-release/apk \
  --revision="$(git rev-parse HEAD)" \
  --version="$(sed -n 's/^version: *//p' pubspec.yaml | cut -d+ -f1)" --build-number=1

flutter build appbundle --flavor prod --release --no-pub --build-number=1
cp build/app/outputs/bundle/prodRelease/app-prod-release.aab build/ci-release/app-prod-release.aab
python3 .github/scripts/archive_android_symbols.py \
  build/ci-release/app-prod-release.aab build/ci-release/aab \
  --revision="$(git rev-parse HEAD)" \
  --version="$(sed -n 's/^version: *//p' pubspec.yaml | cut -d+ -f1)" --build-number=1

java -jar "$bundletool" build-apks --bundle=build/ci-release/app-prod-release.aab \
  --output=build/ci-release/release.apks --mode=universal \
  --ks="$keystore" --ks-key-alias=ci --ks-pass=pass:android --key-pass=pass:android
unzip -p build/ci-release/release.apks universal.apk > build/ci-release/universal.apk
