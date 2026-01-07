#!/bin/bash
set -e

# Install Flutter
FLUTTER_VERSION="3.27.3"
echo "Installing Flutter $FLUTTER_VERSION..."

curl -fsSL "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz" | tar -xJf -
export PATH="$PATH:$(pwd)/flutter/bin"

# Verify Flutter installation
flutter --version
flutter doctor -v

# Build Flutter web
echo "Building Flutter web..."
flutter build web --release --base-href /

echo "Build completed successfully!"
