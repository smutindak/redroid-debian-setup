#!/bin/bash
# Start all Redroid instances with scrcpy in tmux windows
# Usage: ./start-all-redroid-tmux.sh [clean]

set -e

CLEAN_DATA=false
if [ "$1" == "clean" ]; then
    CLEAN_DATA=true
fi

# Check if tmux is installed
if ! command -v tmux &> /dev/null; then
    echo "❌ tmux is not installed!"
    echo "Install it with: sudo apt install tmux"
    echo ""
    echo "Or use the regular script: ./start-all-redroid.sh"
    exit 1
fi

echo "=========================================="
echo "Starting All Redroid Instances (tmux)"
echo "=========================================="
echo ""

# Get list of redroid services from docker-compose.yml
if [ ! -f docker-compose.yml ]; then
    echo "❌ docker-compose.yml not found!"
    echo "Run ./generate-compose-official.sh first"
    exit 1
fi

INSTANCES=$(grep -E "^\s+redroid[0-9]+:" docker-compose.yml | sed 's/://g' | tr -d ' ')
NUM_INSTANCES=$(echo "$INSTANCES" | wc -l)

echo "Found $NUM_INSTANCES instance(s): $(echo $INSTANCES | tr '\n' ' ')"
echo ""

if [ "$CLEAN_DATA" = true ]; then
    echo "🗑️  Cleaning data directories..."
    for instance in $INSTANCES; do
        instance_num=${instance#redroid}
        data_dir=~/data${instance_num}
        echo "  - Removing $data_dir"
        sudo rm -rf "$data_dir"
        mkdir -p "$data_dir"
    done
    echo "✓ Data directories cleaned"
else
    echo "↪️  Keeping existing data (use './start-all-redroid-tmux.sh clean' to wipe)"
    for instance in $INSTANCES; do
        instance_num=${instance#redroid}
        mkdir -p ~/data${instance_num}
    done
fi

echo ""
echo "🧯 Killing any running adb server..."
adb kill-server 2>/dev/null || true

echo ""
echo "🚀 Starting all Redroid containers..."
docker compose up -d

echo ""
echo "⏳ Waiting for Redroid instances to initialize..."
for i in {1..15}; do
    echo -n "."
    sleep 1
done
echo " Done!"

echo ""
echo "🔌 Connecting ADB to all instances..."
instance_num=1
for instance in $INSTANCES; do
    port=$((5554 + instance_num))
    device="localhost:$port"
    echo "  Connecting to $instance on $device..."
    
    for retry in {1..3}; do
        if adb connect $device 2>/dev/null; then
            echo "    ✓ Connected!"
            break
        else
            echo "    Retry $retry..."
            sleep 2
        fi
    done
    
    instance_num=$((instance_num + 1))
done

sleep 3

echo ""
echo "✅ Connected devices:"
adb devices

echo ""
echo "=========================================="
echo "✓✓✓ All Redroid Instances Running! ✓✓✓"
echo "=========================================="
echo ""

# Show status
echo "Instance Status:"
docker compose ps

echo ""
echo "Available instances:"
instance_num=1
for instance in $INSTANCES; do
    port=$((5554 + instance_num))
    echo "  $instance → localhost:$port"
    instance_num=$((instance_num + 1))
done

echo ""

# Ask if user wants to launch scrcpy
read -p "🖥️  Launch scrcpy for all instances in tmux? (Y/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Nn]$ ]]; then
    echo "🖥️  Setting up tmux session with scrcpy windows..."
    echo ""
    
    SESSION_NAME="redroid-scrcpy"
    
    # Kill existing session if it exists
    tmux kill-session -t $SESSION_NAME 2>/dev/null || true
    
    # Create new session with first instance
    instance_num=1
    first_instance=$(echo "$INSTANCES" | head -n 1)
    port=$((5554 + instance_num))
    device="localhost:$port"
    
    echo "  Creating tmux session '$SESSION_NAME'..."
    tmux new-session -d -s $SESSION_NAME -n "$first_instance" "scrcpy -s $device --window-title 'Redroid - $first_instance'; bash"
    
    # Add remaining instances as new windows
    instance_num=2
    for instance in $(echo "$INSTANCES" | tail -n +2); do
        port=$((5554 + instance_num))
        device="localhost:$port"
        echo "  Adding window for $instance..."
        tmux new-window -t $SESSION_NAME -n "$instance" "scrcpy -s $device --window-title 'Redroid - $instance'; bash"
        instance_num=$((instance_num + 1))
    done
    
    # Select first window
    tmux select-window -t $SESSION_NAME:0
    
    echo ""
    echo "✓ tmux session created with $NUM_INSTANCES windows"
    echo ""
    echo "=========================================="
    echo "tmux Quick Guide"
    echo "=========================================="
    echo ""
    echo "Attaching to session:"
    echo "  tmux attach -t $SESSION_NAME"
    echo ""
    echo "Inside tmux:"
    echo "  Ctrl+b, n          → Next window"
    echo "  Ctrl+b, p          → Previous window"
    echo "  Ctrl+b, 0-9        → Switch to window number"
    echo "  Ctrl+b, w          → List all windows"
    echo "  Ctrl+b, d          → Detach (leave scrcpy running)"
    echo "  Ctrl+b, &          → Kill current window"
    echo "  Ctrl+b, :          → Command prompt"
    echo "    kill-session     → End entire session"
    echo ""
    echo "From outside tmux:"
    echo "  tmux ls                        → List sessions"
    echo "  tmux attach -t $SESSION_NAME   → Reattach"
    echo "  tmux kill-session -t $SESSION_NAME → Kill session"
    echo ""
    
    # Ask if user wants to attach now
    read -p "📺 Attach to tmux session now? (Y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Nn]$ ]]; then
        echo ""
        echo "Attaching to tmux session..."
        echo "Press Ctrl+b, d to detach and return here"
        sleep 2
        tmux attach -t $SESSION_NAME
    else
        echo ""
        echo "To attach later, run:"
        echo "  tmux attach -t $SESSION_NAME"
    fi
else
    echo "↪️  Skipping scrcpy launch"
    echo ""
    echo "To launch scrcpy manually for each instance:"
    instance_num=1
    for instance in $INSTANCES; do
        port=$((5554 + instance_num))
        echo "  scrcpy -s localhost:$port --window-title 'Redroid $instance_num'"
        instance_num=$((instance_num + 1))
    done
fi

echo ""
echo "=========================================="
echo "🎉 All Set! Enjoy your Redroid instances!"
echo "=========================================="
echo ""
