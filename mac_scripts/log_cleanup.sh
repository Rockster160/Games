#!/usr/bin/env bash

# Running via `crontab -e` daily
# /Users/rocco/code/games/mac_scripts/log_cleanup.sh

# Truncate any */log/*.log to max 5MB
find . -type f -path "*/log/*.log" ! -name "pry_log_*.log" -size +5M -print0 |
while IFS= read -r -d '' file; do
  echo "Truncating $file"
  # Keep last 5MB
  tail -c 5M "$file" > "$file.tmp" && mv "$file.tmp" "$file"
done

# Delete pry_log_* older than 2 days
find . -type f -path "*/log/pry_log_*.log" -mtime +2 -print0 |
while IFS= read -r -d '' file; do
  echo "Deleting $file"
  rm -f "$file"
done

return 0
