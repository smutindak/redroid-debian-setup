#!/bin/bash
# Generate docker-compose.yml for multiple redroid instances (Official Method)
# Uses numbered binder devices: binder1-3 for instance1, binder4-6 for instance2, etc.

if [ $# -ne 1 ]; then
    echo "Usage: $0 <number_of_instances>"
    echo "Example: $0 2"
    echo ""
    echo "Note: Each instance requires 3 binder devices."
    echo "Make sure you have enough devices loaded:"
    echo "  sudo modprobe binder_linux devices=binder1,binder2,...,binderN"
    echo "  (where N = number_of_instances * 3)"
    exit 1
fi

NUM_INSTANCES=$1

if ! [[ "$NUM_INSTANCES" =~ ^[0-9]+$ ]] || [ "$NUM_INSTANCES" -lt 1 ]; then
    echo "Error: Number of instances must be a positive integer"
    exit 1
fi

# Calculate required binder devices
REQUIRED_DEVICES=$((NUM_INSTANCES * 3))

echo "Generating compose for $NUM_INSTANCES instance(s)..."
echo "This requires $REQUIRED_DEVICES binder devices (binder1-binder$REQUIRED_DEVICES)"
echo ""

# Start writing docker-compose.yml
cat > docker-compose.yml << 'EOF'
services:
EOF

# Generate each service
for i in $(seq 1 $NUM_INSTANCES); do
    PORT=$((5554 + i))
    
    # Calculate which binder devices this instance uses
    BINDER_START=$(( (i - 1) * 3 + 1 ))
    BINDER1=$((BINDER_START))
    BINDER2=$((BINDER_START + 1))
    BINDER3=$((BINDER_START + 2))
    
    cat >> docker-compose.yml << EOF
  redroid${i}:
    image: redroid/redroid:12.0.0_64only-latest
    container_name: redroid${i}
    privileged: true
    pull_policy: always
    ports:
      - "${PORT}:5555"
    volumes:
      - ~/data${i}:/data
      - /dev/binder${BINDER1}:/dev/binder
      - /dev/binder${BINDER2}:/dev/hwbinder
      - /dev/binder${BINDER3}:/dev/vndbinder
    command:
      - androidboot.redroid_width=1440
      - androidboot.redroid_height=3120
      - androidboot.redroid_dpi=560
      - androidboot.redroid_gpu_mode=host

EOF
done

echo "✓ Generated docker-compose.yml with ${NUM_INSTANCES} redroid instances"
echo "  Ports: 5555 - $((5554 + NUM_INSTANCES))"
echo "  Data folders: ~/data1 - ~/data${NUM_INSTANCES}"
echo "  Binder devices: /dev/binder1 - /dev/binder${REQUIRED_DEVICES}"
echo ""
echo "Before starting, ensure binder devices are loaded:"
echo "  sudo modprobe binder_linux devices=binder1,binder2,binder3,binder4,binder5,binder6"
echo "  sudo chmod 666 /dev/binder*"
echo ""
echo "Or run the setup script:"
echo "  sudo ./setup-redroid-official.sh"
echo ""
echo "To start all instances:"
echo "  docker compose up -d"
echo ""
echo "To start specific instances:"
echo "  docker compose up -d redroid1 redroid2"
