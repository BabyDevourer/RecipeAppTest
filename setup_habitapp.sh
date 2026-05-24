#!/bin/bash

# HabitApp Setup Utility
# This script ensures the local development environment is ready.

echo "🚀 Starting HabitApp setup..."

# Check for Node.js/npx
if ! command -v npx &> /dev/null; then
    echo "❌ Error: npx is not installed. Please install Node.js."
    exit 1
fi

# Check for Xcode tools
if ! command -v xcrun &> /dev/null; then
    echo "❌ Error: Xcode Command Line Tools are not installed."
    exit 1
fi

echo "✅ Environment check passed."

# Provision MCP configurations
echo "⚙️  Syncing MCP configurations..."
if [ -f "mcp-origin.json" ]; then
    echo "✅ mcp-origin.json found."
else
    echo "⚠️  Warning: mcp-origin.json missing. Using defaults."
fi

echo "✨ Setup complete! Happy coding."
