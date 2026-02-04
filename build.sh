#!/bin/bash

# Build script for Flutter Kiosk Android App
echo "Building Flutter Kiosk Android App..."

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo "Flutter is not installed. Please install Flutter first."
    exit 1
fi

# Clean previous builds
echo "Cleaning previous builds..."
flutter clean

# Get dependencies
echo "Getting dependencies..."
flutter pub get

# Build APK for release
echo "Building APK for release..."
flutter build apk --release --target-platform android-arm64

# Build App Bundle for Play Store
echo "Building App Bundle for Play Store..."
flutter build appbundle --release

echo "Build completed!"
echo "APK location: build/app/outputs/flutter-apk/app-release.apk"
echo "App Bundle location: build/app/outputs/bundle/release/app-release.aab"

# Optional: Install on connected device
read -p "Install on connected device? (y/n): " install
if [ "$install" = "y" ]; then
    echo "Installing on connected device..."
    flutter install --release
fi

echo "Build process completed!"