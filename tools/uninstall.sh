#!/bin/bash
# Remove the display sleep guard and restore normal sleep. Run with sudo.
launchctl bootout system/com.local.display-sleep-guard 2>/dev/null
rm -f /Library/LaunchDaemons/com.local.display-sleep-guard.plist /usr/local/libexec/display-sleep-guard.sh
pmset -a disablesleep 0
echo "removed; sleep restored"
