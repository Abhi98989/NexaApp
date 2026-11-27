#!/usr/bin/env bash
set -euo pipefail

SYMBOLS_DIR="build/app/outputs/symbols"
mkdir -p "$SYMBOLS_DIR"

echo "Building obfuscated Android App Bundle (AAB)..."
flutter build appbundle --release \
  --obfuscate \
  --split-debug-info="$SYMBOLS_DIR"

if [[ "$(uname -s)" == "Darwin" ]]; then
  echo "Building obfuscated iOS IPA..."
  flutter build ipa --release \
    --obfuscate \
    --split-debug-info="$SYMBOLS_DIR"
else
  echo "Skipping iOS IPA build (requires macOS / Xcode)."
  echo "Run on macOS: flutter build ipa --release --obfuscate --split-debug-info=$SYMBOLS_DIR"
fi
