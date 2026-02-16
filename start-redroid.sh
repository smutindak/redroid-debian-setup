#!/bin/bash
# Redroid startup script with cleanup and scrcpy
# Usage: ./start-redroid.sh [instance_name] [port]

set -e

# Default values
INSTANCE=${1:-redroid1}
PORT=${2:-5555}
DATA_DIR=~/data${INSTANCE#redroid}
DEVICE=localhost:$PORT

echo "=========================================="
echo "Starting Redroid: $INSTANCE"
echo "=========================================="
echo ""
echo "Instance: $INSTANCE"
echo "Port: $PORT"
echo "Data directory: $DATA_DIR"
echo "Device: $DEVICE"
echo ""

# Ask for confirmation before cleaning data
read -p "🗑️  Remove existing data directory? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "🧹 Removing old data directory..."
    sudo rm -rf "$DATA_DIR"
    mkdir -p "$DATA_DIR"
    echo "✓ Data directory cleaned"
else
    echo "↪️  Keeping existing data directory"
    mkdir -p "$DATA_DIR"
fi

echo ""
echo "🧯 Killing any running adb server..."
adb kill-server 2>/dev/null || true

echo ""
echo "🚀 Starting Redroid container..."
docker compose up -d $INSTANCE

echo ""
echo "⏳ Waiting for Redroid to initialize..."
for i in {1..15}; do
    echo -n "."
    sleep 1
done
echo " Done!"

echo ""
echo "🔌 Connecting ADB to Redroid on $DEVICE..."
# Try to connect multiple times
for i in {1..5}; do
    if adb connect $DEVICE 2>/dev/null; then
        echo "✓ Connected!"
        break
    else
        echo "Attempt $i failed, retrying..."
        sleep 2
    fi
done

# Wait a moment to ensure connection is stable
sleep 3

echo ""
echo "✅ Connected devices:"
adb devices

echo ""
echo "📱 Redroid is ready!"
echo ""

# Ask if user wants to launch scrcpy
read -p "🖥️  Launch scrcpy? (Y/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Nn]$ ]]; then
    echo "🖥️  Launching scrcpy..."
    scrcpy -s $DEVICE --window-title "Redroid - $INSTANCE"
else
    echo "↪️  Skipping scrcpy launch"
    echo ""
    echo "To launch scrcpy manually:"
    echo "  scrcpy -s $DEVICE"
fi

echo ""
echo "=========================================="
echo "Redroid $INSTANCE is running!"
echo "=========================================="
echo ""
echo "Useful commands:"
echo "  View logs:       docker compose logs -f $INSTANCE"
echo "  Stop instance:   docker compose stop $INSTANCE"
echo "  Restart:         docker compose restart $INSTANCE"
echo "  ADB shell:       adb -s $DEVICE shell"
echo "  Install APK:     adb -s $DEVICE install app.apk"
echo "  Launch scrcpy:   scrcpy -s $DEVICE"
echo ""
