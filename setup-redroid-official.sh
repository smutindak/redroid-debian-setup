#!/bin/bash
# Setup binder devices following official Redroid documentation for Debian

set -e

echo "=========================================="
echo "Redroid Setup (Official Method)"
echo "=========================================="
echo ""

if [ "$EUID" -ne 0 ]; then 
    echo "Error: This script must be run as root"
    exit 1
fi

echo "[1/3] Loading binder module with numbered devices..."
echo ""

# Remove module if already loaded
modprobe -r binder_linux 2>/dev/null || true
sleep 1

# Load with 6 numbered devices (allows 2 redroid containers)
modprobe binder_linux devices=binder1,binder2,binder3,binder4,binder5,binder6

echo "✓ Module loaded"
sleep 1

echo ""
echo "[2/3] Setting permissions..."
chmod 666 /dev/binder*
echo "✓ Permissions set"

echo ""
echo "[3/3] Verifying devices..."
echo ""
ls -la /dev/binder*

echo ""
echo "=========================================="
echo "✓✓✓ Setup Complete! ✓✓✓"
echo "=========================================="
echo ""
echo "Created devices:"
echo "  /dev/binder1, /dev/binder2, /dev/binder3 → for redroid1"
echo "  /dev/binder4, /dev/binder5, /dev/binder6 → for redroid2"
echo ""
echo "Making persistent..."

# Add to /etc/modules
if ! grep -q "^binder_linux" /etc/modules 2>/dev/null; then
    echo "binder_linux" >> /etc/modules
    echo "✓ Added to /etc/modules"
fi

# Create module options
mkdir -p /etc/modprobe.d
echo 'options binder_linux devices="binder1,binder2,binder3,binder4,binder5,binder6"' > /etc/modprobe.d/binder.conf
echo "✓ Created /etc/modprobe.d/binder.conf"

# Create systemd service
cat > /etc/systemd/system/binder-setup.service << 'SERVICE'
[Unit]
Description=Setup binder devices for Redroid
After=local-fs.target
Before=docker.service

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/sbin/modprobe binder_linux devices=binder1,binder2,binder3,binder4,binder5,binder6
ExecStartPost=/bin/chmod 666 /dev/binder*

[Install]
WantedBy=multi-user.target
SERVICE

systemctl daemon-reload
systemctl enable binder-setup.service
echo "✓ Created systemd service"

echo ""
echo "You can now start Redroid with:"
echo "  docker compose up -d"
echo ""
echo "Or use the individual docker run commands from the documentation"
echo ""
