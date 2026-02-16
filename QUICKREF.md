# Redroid Quick Reference

## Initial Setup (Once)
```bash
sudo ./setup-redroid-official.sh
./generate-compose-official.sh 2
```

## Start/Stop

### Start All Instances
```bash
./start-all-redroid.sh          # Separate terminal windows
./start-all-redroid-tmux.sh     # tmux session (advanced)
./start-all-redroid.sh clean    # Start with fresh data
```

### Start Single Instance
```bash
./start-redroid.sh redroid1 5555
```

### Stop
```bash
./stop-redroid.sh all           # Stop all
./stop-redroid.sh redroid1      # Stop one
docker compose down             # Nuclear option
```

## Common Commands

### ADB
```bash
adb devices                              # List devices
adb connect localhost:5555               # Connect
adb -s localhost:5555 shell              # Shell
adb -s localhost:5555 install app.apk    # Install APK
```

### scrcpy
```bash
scrcpy -s localhost:5555                 # Basic
scrcpy -s localhost:5555 --fullscreen    # Fullscreen
scrcpy -s localhost:5555 --bit-rate 2M   # Lower quality
```

### Docker
```bash
docker compose ps                        # Status
docker compose logs -f redroid1          # View logs
docker compose restart redroid1          # Restart
```

## tmux Shortcuts (if using tmux version)
```
Ctrl+b, 0-9    # Switch to instance
Ctrl+b, n      # Next window
Ctrl+b, p      # Previous window
Ctrl+b, d      # Detach
Ctrl+b, w      # List all windows
```

Reattach: `tmux attach -t redroid-scrcpy`

## Port Map
- redroid1 → 5555
- redroid2 → 5556
- redroid3 → 5557

## Data Directories
- redroid1 → ~/data1
- redroid2 → ~/data2
- redroid3 → ~/data3

## Troubleshooting

### Binder Issues
```bash
ls -la /dev/binder*              # Should show binder1-6
lsmod | grep binder              # Should show binder_linux
sudo ./setup-redroid-official.sh # Re-run setup
```

### Container Issues
```bash
docker compose logs redroid1     # Check logs
docker compose restart redroid1  # Restart
```

### ADB Issues
```bash
adb kill-server                  # Reset ADB
adb connect localhost:5555       # Reconnect
```

## Files
- **README.md** - Full documentation
- **setup-redroid-official.sh** - Initial setup
- **generate-compose-official.sh** - Generate config
- **docker-compose.yml** - Container config
- **start-all-redroid.sh** - Start with separate terminals
- **start-all-redroid-tmux.sh** - Start with tmux
- **start-redroid.sh** - Start single instance
- **stop-redroid.sh** - Stop instances
