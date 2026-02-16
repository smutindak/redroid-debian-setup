# Redroid Multi-Instance Setup for Debian

Complete production-ready setup for running multiple Redroid (Android in Docker) instances on Debian with kernel 6.12.x.

## 🚀 Quick Start (3 Commands)

```bash
# 1. Setup binder devices (one-time setup)
sudo ./setup-redroid-official.sh

# 2. Generate docker-compose for 2 instances
./generate-compose-official.sh 2

# 3. Start everything with scrcpy in separate windows
./start-all-redroid.sh
```

That's it! You'll have 2 Android instances running with screen mirroring.

## 📦 What You Get

### Core Setup Files
- **setup-redroid-official.sh** - Initial binder setup (run once)
- **docker-compose.yml** - Container configuration (pre-generated for 2 instances)
- **generate-compose-official.sh** - Generate config for N instances

### Management Scripts
- **start-all-redroid.sh** - Start all instances + scrcpy in separate terminal windows
- **start-all-redroid-tmux.sh** - Start all instances + scrcpy in tmux (advanced)
- **start-redroid.sh** - Start single instance interactively
- **stop-redroid.sh** - Stop instances cleanly

## 📋 Prerequisites

```bash
# Install Docker
sudo apt update
sudo apt install docker.io docker-compose

# Add your user to docker group
sudo usermod -aG docker $USER
# Log out and back in

# Install ADB and scrcpy
sudo apt install adb scrcpy

# Optional: Install tmux for better window management
sudo apt install tmux
```

## 🔧 Detailed Setup

### Step 1: Initial System Setup (One Time Only)

```bash
sudo ./setup-redroid-official.sh
```

This will:
- ✅ Load `binder_linux` kernel module with devices
- ✅ Set proper permissions (chmod 666)
- ✅ Create systemd service for auto-start on boot
- ✅ Configure module options

**What gets created:**
```
/dev/binder1, /dev/binder2, /dev/binder3,
/dev/binder4, /dev/binder5, /dev/binder6
```

**Persistent configuration:**
```
/etc/modprobe.d/binder.conf
/etc/systemd/system/binder-setup.service
/etc/modules
```

### Step 2: Generate Docker Compose

```bash
# For 2 instances (recommended, uses 6 binder devices)
./generate-compose-official.sh 2

# For 3 instances (uses 9 binder devices)
./generate-compose-official.sh 3

# For more instances, first increase binder devices
```

**Device allocation:**
- Instance 1: `binder1`, `binder2`, `binder3`
- Instance 2: `binder4`, `binder5`, `binder6`
- Instance 3: `binder7`, `binder8`, `binder9`
- etc.

### Step 3: Start Your Instances

#### Option A: Auto-detect Terminal (Easiest)

```bash
# Start with existing data
./start-all-redroid.sh

# Start with fresh/clean data
./start-all-redroid.sh clean
```

Features:
- 🖥️ Launches each scrcpy in a **separate terminal window**
- 🔍 Auto-detects: gnome-terminal, konsole, xfce4-terminal, xterm, terminator, alacritty, kitty
- 📱 Each instance gets its own labeled window
- 🎯 Windows positioned with offsets so you can see them all

#### Option B: tmux Session (Advanced, Recommended)

```bash
# Install tmux first
sudo apt install tmux

# Start instances
./start-all-redroid-tmux.sh
```

Features:
- 📺 All scrcpy instances in **one tmux session**
- ⌨️ Switch between instances with keyboard shortcuts
- 🔄 Detach/reattach anytime
- 💪 Survives terminal disconnects

**tmux keyboard shortcuts:**
```
Ctrl+b, 0-9    → Switch to instance number
Ctrl+b, n      → Next instance
Ctrl+b, p      → Previous instance
Ctrl+b, w      → List all instances
Ctrl+b, d      → Detach (keeps running)
```

**Reattach later:**
```bash
tmux attach -t redroid-scrcpy
```

#### Option C: Manual Control

```bash
# Start containers only
docker compose up -d

# Connect ADB manually
adb connect localhost:5555
adb connect localhost:5556

# Launch scrcpy manually
scrcpy -s localhost:5555 --window-title "Instance 1" &
scrcpy -s localhost:5556 --window-title "Instance 2" &
```

## 🎮 Usage

### Port Mapping

| Instance  | ADB Port | Access                    |
|-----------|----------|---------------------------|
| redroid1  | 5555     | `adb -s localhost:5555`  |
| redroid2  | 5556     | `adb -s localhost:5556`  |
| redroid3  | 5557     | `adb -s localhost:5557`  |

### Data Directories

- **redroid1** → `~/data1`
- **redroid2** → `~/data2`
- **redroid3** → `~/data3`

### ADB Commands

```bash
# List connected devices
adb devices

# Shell access
adb -s localhost:5555 shell

# Install APK
adb -s localhost:5555 install app.apk

# Push file to device
adb -s localhost:5555 push file.txt /sdcard/

# Pull file from device
adb -s localhost:5555 pull /sdcard/file.txt

# Screenshot
adb -s localhost:5555 exec-out screencap -p > screenshot.png

# Screen recording
adb -s localhost:5555 shell screenrecord /sdcard/demo.mp4
```

### scrcpy Commands

```bash
# Basic connection
scrcpy -s localhost:5555

# Custom window title
scrcpy -s localhost:5555 --window-title "My Phone"

# Fullscreen
scrcpy -s localhost:5555 --fullscreen

# Lower bitrate for slower connections
scrcpy -s localhost:5555 --bit-rate 2M

# Turn off device screen while mirroring
scrcpy -s localhost:5555 --turn-screen-off

# Record screen to file
scrcpy -s localhost:5555 --record=file.mp4
```

### Docker Compose Commands

```bash
# Start all instances
docker compose up -d

# Start specific instance
docker compose up -d redroid1

# Stop all
docker compose down

# Stop specific instance
docker compose stop redroid1

# Restart all
docker compose restart

# View logs (all)
docker compose logs -f

# View logs (specific)
docker compose logs -f redroid1

# Check status
docker compose ps
```

## 🔧 Customization

### Change Screen Resolution

Edit `docker-compose.yml`:
```yaml
command:
  - androidboot.redroid_width=1920   # Change width
  - androidboot.redroid_height=1080  # Change height  
  - androidboot.redroid_dpi=240      # Change DPI
  - androidboot.redroid_gpu_mode=host
```

Then restart:
```bash
docker compose restart redroid1
```

### Add More Instances

1. **Increase binder devices** (if needed):
```bash
# Edit module config
sudo nano /etc/modprobe.d/binder.conf

# Change to (example for 5 instances = 15 devices):
options binder_linux devices="binder1,binder2,binder3,binder4,binder5,binder6,binder7,binder8,binder9,binder10,binder11,binder12,binder13,binder14,binder15"

# Reload module
sudo modprobe -r binder_linux
sudo modprobe binder_linux devices="binder1,binder2,binder3,binder4,binder5,binder6,binder7,binder8,binder9,binder10,binder11,binder12,binder13,binder14,binder15"
sudo chmod 666 /dev/binder*
```

2. **Regenerate compose:**
```bash
./generate-compose-official.sh 5
```

3. **Start:**
```bash
./start-all-redroid.sh
```

### Reset an Instance

```bash
# Stop the instance
docker compose stop redroid1

# Delete data
sudo rm -rf ~/data1
mkdir ~/data1

# Start fresh
docker compose up -d redroid1
adb connect localhost:5555
```

## 🐛 Troubleshooting

### Check binder devices
```bash
ls -la /dev/binder*
# Should show: binder1, binder2, binder3, etc.
```

### Check binder module
```bash
lsmod | grep binder
# Should show: binder_linux
```

### Reload binder module
```bash
sudo modprobe -r binder_linux
sudo modprobe binder_linux devices="binder1,binder2,binder3,binder4,binder5,binder6"
sudo chmod 666 /dev/binder*
```

### Container won't start
```bash
# Check logs
docker compose logs redroid1

# Check Docker is running
systemctl status docker

# Check permissions
ls -la /dev/binder*  # Should be 666
```

### ADB won't connect
```bash
# Restart ADB
adb kill-server
adb start-server

# Check container is running
docker compose ps

# Try manual connect
adb connect localhost:5555

# Check for port conflicts
sudo lsof -i :5555
```

### scrcpy issues
```bash
# Check ADB connection first
adb devices

# Try with specific device
scrcpy -s localhost:5555

# Lower bitrate if laggy
scrcpy -s localhost:5555 --bit-rate 2M --max-fps 30
```

### Terminal not detected
If `start-all-redroid.sh` doesn't detect your terminal:
```bash
# Install a supported terminal
sudo apt install gnome-terminal

# Or use tmux version
sudo apt install tmux
./start-all-redroid-tmux.sh

# Or launch scrcpy manually in background
scrcpy -s localhost:5555 --window-title "Instance 1" &
scrcpy -s localhost:5556 --window-title "Instance 2" &
```

## 📊 System Requirements

- **OS:** Debian 11/12 or compatible Linux
- **Kernel:** 5.0+ (tested on 6.12.x)
- **RAM:** 1-2GB per instance recommended
- **Storage:** 2-4GB per instance
- **Software:**
  - Docker & Docker Compose
  - ADB (Android Debug Bridge)
  - scrcpy (optional but recommended)
  - tmux (optional, for tmux version)

## 🎯 Performance Tips

- 💾 Use **SSD storage** for data directories
- 🧠 Allocate sufficient **RAM** to Docker
- 🎮 Use `androidboot.redroid_gpu_mode=host` for better graphics
- 📉 Limit concurrent instances based on system resources
- ⚙️ Consider Docker resource limits for production:
  ```yaml
  deploy:
    resources:
      limits:
        cpus: '2'
        memory: 2G
  ```

## 🔐 Security Notes

- Instances run in **privileged mode** (required for binder)
- Each instance is **isolated** with its own data directory
- No network isolation by default - consider adding if needed
- ADB is exposed on localhost only by default

## 📚 Official Documentation

- **Device Mappings** (this setup):
  ```yaml
  volumes:
    - /dev/binder1:/dev/binder
    - /dev/binder2:/dev/hwbinder
    - /dev/binder3:/dev/vndbinder
  ```

- **Official Redroid:** https://github.com/remote-android/redroid-doc
- **scrcpy:** https://github.com/Genymobile/scrcpy
- **ADB:** https://developer.android.com/tools/adb

## 📝 Example Use Cases

- 🧪 **App Testing** - Test apps on multiple Android versions
- 🤖 **Automation** - Run automated tests or scripts
- 🎮 **Gaming** - Multiple game instances (use at your own risk)
- 🔧 **Development** - Android app development without physical devices
- 📱 **Device Farm** - Personal mobile device farm

## 🆘 Getting Help

If you encounter issues:

1. Check the troubleshooting section above
2. Review Docker logs: `docker compose logs -f`
3. Check system logs: `dmesg | tail -50`
4. Verify binder setup: `ls -la /dev/binder*`

## 📄 License

These scripts are provided as-is for use with Redroid. Redroid itself is subject to its own license terms.

---

**🎉 Enjoy your Redroid instances!**

For questions or issues, refer to the official Redroid documentation.
