#!/bin/bash
set -e

# Set Xcode developer path
export DEVELOPER_DIR="/Applications/Xcode.app/Contents/Developer"

echo "🔨 Building RecipeHub for iOS Simulator..."
xcodebuild -scheme RecipeHub -destination "platform=iOS Simulator,name=iPhone 17 Pro Max" -derivedDataPath build/DerivedData build

echo "📦 Bundling into RecipeHub.app..."
cp build/DerivedData/Build/Products/Debug-iphonesimulator/RecipeHub RecipeHub.app/RecipeHub

echo "🔏 Code signing RecipeHub.app..."
# Strip all extended attributes (such as Finder info or quarantine tags)
xattr -cr RecipeHub.app
# Remove any temporary hidden files
find RecipeHub.app -name ".DS_Store" -depth -exec rm {} \; || true
codesign --force --sign - --timestamp=none RecipeHub.app

echo "📱 Booting simulator..."
# Open the Simulator app first to make sure UI is visible
open -a Simulator
# Boot our specific simulator ID (iPhone 17 Pro Max)
xcrun simctl boot "9B94F0A8-34BB-43AD-8258-57B89ED8486C" || true

echo "📲 Installing RecipeHub.app on the booted simulator..."
xcrun simctl install booted RecipeHub.app

echo "🚀 Launching RecipeHub..."
xcrun simctl launch booted com.tonyphan.RecipeHub

echo "✨ Done! App should now be running on the simulator."
