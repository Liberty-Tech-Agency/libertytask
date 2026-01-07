#!/bin/bash
set -e

# Install Flutter 3.35.5 (includes Dart 3.9.2 as required by pubspec.yaml)
FLUTTER_VERSION="3.35.5"
echo "Installing Flutter $FLUTTER_VERSION..."

# Download Flutter SDK
curl -fsSL "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz" | tar -xJf -
export PATH="$PATH:$(pwd)/flutter/bin"

# Disable analytics
flutter config --no-analytics

# Verify Flutter installation
flutter --version

# Build Flutter web
echo "Building Flutter web..."
flutter build web --release --base-href /

echo "Build completed successfully!"
