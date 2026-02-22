#!/usr/bin/env bash
set -euo pipefail

echo "=== CodeGraph Container Setup ==="

# 1. Check/install Node.js
echo ""
echo "--- Checking Node.js ---"
if command -v node &>/dev/null; then
    NODE_VER=$(node --version)
    echo "Node.js $NODE_VER found."
else
    echo "Installing Node.js 18..."
    curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
    apt-get install -y nodejs
    echo "Node.js $(node --version) installed."
fi

# 2. Install dependency-cruiser
echo ""
echo "--- Installing dependency-cruiser ---"
if command -v depcruise &>/dev/null; then
    echo "dependency-cruiser $(depcruise --version) already installed."
else
    npm install -g dependency-cruiser
    echo "dependency-cruiser $(depcruise --version) installed."
fi

# 3. Verify
echo ""
echo "--- Verification ---"
echo "Node.js: $(node --version)"
echo "npm: $(npm --version)"
echo "depcruise: $(depcruise --version)"

echo ""
echo "=== Container setup complete ==="
