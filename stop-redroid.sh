#!/bin/bash
# Stop Redroid instances
# Usage: ./stop-redroid.sh [instance_name]
#   or:  ./stop-redroid.sh all

set -e

INSTANCE=${1:-all}

echo "=========================================="
echo "Stopping Redroid"
echo "=========================================="
echo ""

# Disconnect ADB first
echo "🔌 Disconnecting ADB devices..."
adb disconnect 2>/dev/null || true

if [ "$INSTANCE" == "all" ]; then
    echo "🛑 Stopping all Redroid instances..."
    docker compose down
    echo "✓ All instances stopped"
else
    echo "🛑 Stopping $INSTANCE..."
    docker compose stop $INSTANCE
    echo "✓ $INSTANCE stopped"
fi

echo ""
echo "=========================================="
echo "✓ Done!"
echo "=========================================="
echo ""

if [ "$INSTANCE" == "all" ]; then
    echo "To start again:"
    echo "  ./start-all-redroid.sh"
    echo ""
    echo "To clean data and start fresh:"
    echo "  ./start-all-redroid.sh clean"
else
    echo "To start again:"
    echo "  docker compose up -d $INSTANCE"
    echo "  adb connect localhost:PORT"
fi

echo ""
