#!/usr/bin/env bash
set -euo pipefail

echo "=== CodeGraph Host Setup (macOS) ==="

# 1. Start FalkorDB
echo ""
echo "--- Starting FalkorDB ---"
if docker ps --format '{{.Names}}' | grep -q '^falkordb$'; then
    echo "FalkorDB container already running."
elif docker ps -a --format '{{.Names}}' | grep -q '^falkordb$'; then
    echo "Starting existing FalkorDB container..."
    docker start falkordb
else
    echo "Creating FalkorDB container..."
    docker run -d --name falkordb -p 6379:6379 -p 3000:3000 falkordb/falkordb
fi

# 2. Install/start Ollama and pull models
echo ""
echo "--- Setting up Ollama ---"
if ! command -v ollama &>/dev/null; then
    echo "Ollama not found. Install from https://ollama.com/download"
    echo "Then re-run this script."
    exit 1
fi

# Start Ollama if not running
if ! curl -s http://localhost:11434/api/tags &>/dev/null; then
    echo "Starting Ollama..."
    ollama serve &>/dev/null &
    sleep 3
fi

echo "Pulling qwen2.5-coder:7b (description generation)..."
ollama pull qwen2.5-coder:7b

echo "Pulling nomic-embed-text (embeddings)..."
ollama pull nomic-embed-text

# 3. Verify
echo ""
echo "--- Verification ---"
echo -n "FalkorDB: "
if redis-cli -p 6379 ping 2>/dev/null | grep -q PONG; then
    echo "OK (PONG)"
else
    echo "FAILED - check docker ps"
    exit 1
fi

echo -n "Ollama: "
if curl -s http://localhost:11434/api/tags | grep -q "nomic-embed-text"; then
    echo "OK (models loaded)"
else
    echo "FAILED - check ollama serve"
    exit 1
fi

echo ""
echo "=== Setup complete ==="
echo "FalkorDB Browser: http://localhost:3000"
echo "Ollama API:       http://localhost:11434"
echo ""
echo "Now run setup-container.sh inside your Docker container."
