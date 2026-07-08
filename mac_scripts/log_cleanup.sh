#!/usr/bin/env bash

# Daily log cleanup — keeps */log/*.log files under 5MB and prunes old pry logs.
# Also handles rolled variants like dev.log.0, dev.log.1, dev.log.10, etc.
#
# Scheduled via launchd (NOT cron):
#   plist:   ~/Library/LaunchAgents/com.zoro.log-cleanup.plist
#   when:    daily at 03:00, plus once on agent load (login/reboot)
#   stdout:  appended to mac_scripts/log_cleanup.log
#   stderr:  appended to mac_scripts/log_cleanup.err.log
#   (stdout and stderr must be separate files — launchd EX_CONFIGs if they share one path)
#
# Manage:
#   launchctl list | grep com.zoro.log-cleanup            # status (cols: PID exit Label)
#   launchctl print gui/$(id -u)/com.zoro.log-cleanup     # full state, next run, paths
#   launchctl kickstart -k gui/$(id -u)/com.zoro.log-cleanup  # run it now (-k restarts if running)
#   launchctl bootout   gui/$(id -u) ~/Library/LaunchAgents/com.zoro.log-cleanup.plist
#   launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.zoro.log-cleanup.plist
#   (after editing the plist: bootout then bootstrap to reload)
#
# Debugging when things go wrong:
#   - `launchctl list | grep com.zoro.log-cleanup` — middle column is last exit/signal.
#       0    = ok
#       78   = EX_CONFIG (bad path, missing parent dir, or stdout==stderr path)
#       126  = not executable (chmod +x this file)
#       127  = file not found
#       -15  = killed by SIGTERM (usually `kickstart -k` while previous run was active)
#   - `tail -n 100 mac_scripts/log_cleanup.log`     — script's normal output
#   - `tail -n 100 mac_scripts/log_cleanup.err.log` — errors only
#   - `plutil -lint ~/Library/LaunchAgents/com.zoro.log-cleanup.plist` — validate plist syntax
#   - Run by hand to see live: bash -x mac_scripts/log_cleanup.sh
#   - If asleep at 03:00, launchd does NOT auto-catch-up. RunAtLoad covers
#     reboots/logins. For sleep coverage, schedule a wake:
#       sudo pmset repeat wakeorpoweron MTWRFSU 02:55:00

# Truncate any */log/*.log (and rolled variants like *.log.0) to max 5MB.
# Excludes pry_log_* — those are deleted wholesale below.
find /Users/zoro/code -type f -path "*/log/*" \
  \( -name "*.log" -o -name "*.log.[0-9]*" \) \
  ! -name "pry_log_*" \
  -size +5M -print0 |
while IFS= read -r -d '' file; do
  echo "Truncating $file"
  # Keep last 5MB
  tail -c 5M "$file" > "$file.tmp" && mv "$file.tmp" "$file"
done

# Delete pry_log_* (and rolled variants) older than 2 days
find /Users/zoro/code -type f -path "*/log/*" -name "pry_log_*" -mtime +2 -print0 |
while IFS= read -r -d '' file; do
  echo "Deleting $file"
  rm -f "$file"
done

exit 0
