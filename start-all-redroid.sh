#!/bin/bash
# Start all Redroid instances with cleanup option
# Usage: ./start-all-redroid.sh [clean]

set -e

CLEAN_DATA=false
if [ "$1" == "clean" ]; then
    CLEAN_DATA=true
fi

echo "=========================================="
echo "Starting All Redroid Instances"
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
    echo "↪️  Keeping existing data (use './start-all-redroid.sh clean' to wipe)"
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

# Show status of each instance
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
echo "Useful commands:"
echo "  View all logs:     docker compose logs -f"
echo "  View one log:      docker compose logs -f redroid1"
echo "  Stop all:          docker compose down"
echo "  Stop one:          docker compose stop redroid1"
echo "  Restart all:       docker compose restart"
echo "  ADB shell:         adb -s localhost:5555 shell"
echo "  Install APK:       adb -s localhost:5555 install app.apk"
echo "  Launch scrcpy:     scrcpy -s localhost:5555"
echo ""

# Ask if user wants to launch scrcpy for instances
read -p "🖥️  Launch scrcpy for all instances? (Y/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Nn]$ ]]; then
    echo "🖥️  Launching scrcpy in separate terminal windows..."
    echo ""
    
    # Detect available terminal emulator
    TERMINAL=""
    if command -v gnome-terminal &> /dev/null; then
        TERMINAL="gnome-terminal"
    elif command -v konsole &> /dev/null; then
        TERMINAL="konsole"
    elif command -v xfce4-terminal &> /dev/null; then
        TERMINAL="xfce4-terminal"
    elif command -v xterm &> /dev/null; then
        TERMINAL="xterm"
    elif command -v terminator &> /dev/null; then
        TERMINAL="terminator"
    elif command -v alacritty &> /dev/null; then
        TERMINAL="alacritty"
    elif command -v kitty &> /dev/null; then
        TERMINAL="kitty"
    else
        echo "⚠️  No supported terminal emulator found!"
        echo "Supported: gnome-terminal, konsole, xfce4-terminal, xterm, terminator, alacritty, kitty"
        echo ""
        echo "Launching scrcpy in background instead..."
        instance_num=1
        for instance in $INSTANCES; do
            port=$((5554 + instance_num))
            device="localhost:$port"
            echo "  Starting scrcpy for $instance..."
            scrcpy -s $device --window-title "Redroid - $instance" --window-x $((instance_num * 50)) --window-y $((instance_num * 50)) &
            instance_num=$((instance_num + 1))
        done
        echo "✓ scrcpy launched in background"
    fi
    
    if [ -n "$TERMINAL" ]; then
        echo "Using terminal emulator: $TERMINAL"
        echo ""
        
        instance_num=1
        for instance in $INSTANCES; do
            port=$((5554 + instance_num))
            device="localhost:$port"
            title="Redroid - $instance"
            
            echo "  Opening terminal for $instance..."
            
            case $TERMINAL in
                gnome-terminal)
                    gnome-terminal --title="$title" -- bash -c "scrcpy -s $device --window-title '$title'; exec bash" &
                    ;;
                konsole)
                    konsole --title "$title" -e bash -c "scrcpy -s $device --window-title '$title'; exec bash" &
                    ;;
                xfce4-terminal)
                    xfce4-terminal --title="$title" -e "bash -c 'scrcpy -s $device --window-title \"$title\"; exec bash'" &
                    ;;
                xterm)
                    xterm -title "$title" -e bash -c "scrcpy -s $device --window-title '$title'; exec bash" &
                    ;;
                terminator)
                    terminator --title="$title" -e "bash -c 'scrcpy -s $device --window-title \"$title\"; exec bash'" &
                    ;;
                alacritty)
                    alacritty --title "$title" -e bash -c "scrcpy -s $device --window-title '$title'; exec bash" &
                    ;;
                kitty)
                    kitty --title "$title" bash -c "scrcpy -s $device --window-title '$title'; exec bash" &
                    ;;
            esac
            
            sleep 1  # Small delay between launching terminals
            instance_num=$((instance_num + 1))
        done
        
        echo ""
        echo "✓ Launched scrcpy in $NUM_INSTANCES terminal windows"
        echo ""
        echo "💡 Tip: Close the terminal window to stop scrcpy for that instance"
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
