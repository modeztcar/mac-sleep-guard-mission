#!/bin/bash
# Install (or update) the display sleep guard LaunchDaemon. Run with sudo.
set -e
cd "$(dirname "$0")"
mkdir -p /usr/local/libexec
install -o root -g wheel -m 755 display-sleep-guard.sh /usr/local/libexec/
install -o root -g wheel -m 644 com.local.display-sleep-guard.plist /Library/LaunchDaemons/
if launchctl print system/com.local.display-sleep-guard >/dev/null 2>&1; then
  launchctl kickstart -k system/com.local.display-sleep-guard
else
  launchctl bootstrap system /Library/LaunchDaemons/com.local.display-sleep-guard.plist
fi
echo "installed; log: /var/log/display-sleep-guard.log"
