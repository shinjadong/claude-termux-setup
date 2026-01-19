#!/system/bin/sh
# Wait for storage to be ready
while [ ! -d /storage/emulated/0 ]; do
    sleep 1
done
sleep 3

# Create mount point if not exists
mkdir -p /storage/emulated/0/TermuxHome

# Bind mount Termux home
mount --bind /data/data/com.termux/files/home /storage/emulated/0/TermuxHome

# Set permissions for Obsidian access
chmod -R o+rX /data/data/com.termux/files/home

# Claude Code tmp directory fix
mkdir -p /data/data/com.termux/files/usr/tmp/claude-tmp
chmod 777 /data/data/com.termux/files/usr/tmp/claude-tmp
mount --bind /data/data/com.termux/files/usr/tmp/claude-tmp /tmp 2>/dev/null || true
