#!/bin/bash

# Embedded Linux Network IDS
# FastAPI Dashboard Startup Script

# Project directory resolution
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

if [ -x "$PROJECT_DIR/.venv/bin/python" ]; then
    PYTHON="$PROJECT_DIR/.venv/bin/python"
elif command -v python3 > /dev/null 2>&1; then
    PYTHON="$(command -v python3)"
else
    PYTHON="python"
fi

echo "======================================"
echo " Embedded Linux Network IDS"
echo " Starting FastAPI Dashboard"
echo "======================================"

cd "$PROJECT_DIR" || exit 1

if ! command -v "$PYTHON" > /dev/null 2>&1; then
    echo "ERROR: Python executable not found!"
    exit 1
fi

exec "$PYTHON" -m uvicorn app.main:app \
    --host 127.0.0.1 \
    --port 8000
