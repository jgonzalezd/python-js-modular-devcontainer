#!/bin/bash

# DevContainer Initialization Script
# This script orchestrates the complete setup of the development environment

set -e

echo "🚀 Initializing Development Environment..."
echo "=========================================="

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Run SSH setup
echo ""
echo "📡 Setting up SSH configuration..."
"${SCRIPT_DIR}/setup-ssh.sh"

# Run aliases setup
echo ""
echo "⚡ Setting up development aliases..."
"${SCRIPT_DIR}/setup-aliases.sh"

echo ""
echo "🎉 Development environment ready!"
echo "================================="
echo "✅ SSH configured for GitHub access"
echo "✅ Development aliases available"
echo ""
echo "Note: Dependencies should be installed per subproject using their own setup-dependencies.sh script"
echo ""
echo "Available commands:"
echo "  - switch-ruby: List Ruby versions"
echo "  - switch-python: List Python versions"
echo "  - switch-node: List Node versions"
