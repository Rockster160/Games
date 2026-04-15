#!/usr/bin/env zsh
# Test scripts for timed.zsh
# Source timed.zsh first, then run any of these.

# 1. Basic timer — just waits
#    timed sleep 3

# 2. With time estimate, finishes under
#    timed -t 10s sleep 5

# 3. Overtime handling — should go red
#    timed -t 2s sleep 5

# 4. Color preservation
#    timed ls --color /tmp

# 5. Long output with 1000-line cap
#    timed -t 5s seq 1 2000

# 6. Simulated build — colored output over time
test_build() {
  local modules=(
    "core/auth"
    "core/database"
    "core/cache"
    "lib/http-client"
    "lib/validators"
    "lib/serializers"
    "services/users"
    "services/billing"
    "services/notifications"
    "services/search"
    "api/routes"
    "api/middleware"
    "api/controllers"
    "workers/email"
    "workers/indexer"
  )

  printf '\e[1;36m=== Building project ===\e[0m\n\n'

  for mod in "${modules[@]}"; do
    printf '\e[33m[compile]\e[0m %s ...' "$mod"
    sleep $(( RANDOM % 3 + 1 ))

    if (( RANDOM % 10 == 0 )); then
      printf ' \e[1;33mwarning:\e[0m unused variable\n'
    else
      printf ' \e[32mok\e[0m\n'
    fi
  done

  echo ""
  printf '\e[33m[link]\e[0m combining modules ...'
  sleep 2
  printf ' \e[32mok\e[0m\n'

  echo ""
  printf '\e[1;32m=== Build complete: 15 modules ===\e[0m\n'
}
#    timed -t 30s test_build

# 7. Simulated test suite — lots of output with progress
test_suite() {
  local pass=0 fail=0 total=48

  printf '\e[1;36mRunning %d tests...\e[0m\n\n' "$total"

  for i in $(seq 1 $total); do
    local name="test_$(head -c 8 /dev/urandom | xxd -p | head -c 12)"
    sleep 0.2

    if (( RANDOM % 15 == 0 )); then
      printf '  \e[31m✗\e[0m %s — \e[31mExpected 200, got 500\e[0m\n' "$name"
      (( fail++ ))
    else
      printf '  \e[32m✓\e[0m %s\n' "$name"
      (( pass++ ))
    fi
  done

  echo ""
  printf '\e[1m%d passed\e[0m, ' "$pass"
  if (( fail > 0 )); then
    printf '\e[1;31m%d failed\e[0m\n' "$fail"
    return 1
  else
    printf '\e[32m0 failed\e[0m\n'
  fi
}
#    timed -t 15s test_suite

# 8. Streaming log output — fast scrolling text
test_log_stream() {
  local endpoints=("GET /api/users" "POST /api/login" "GET /api/search?q=foo"
                    "DELETE /api/users/42" "PUT /api/settings" "GET /health")
  local codes=(200 200 200 200 200 201 204 301 400 401 404 500)

  for i in $(seq 1 200); do
    local ep="${endpoints[$(( RANDOM % ${#endpoints[@]} + 1 ))]}"
    local code="${codes[$(( RANDOM % ${#codes[@]} + 1 ))]}"
    local ms=$(( RANDOM % 500 + 5 ))

    local color=32
    (( code >= 400 )) && color=33
    (( code >= 500 )) && color=31

    printf '%s \e[%dm%d\e[0m %s \e[90m%dms\e[0m\n' \
      "$(date +%H:%M:%S)" "$color" "$code" "$ep" "$ms"

    sleep 0.05
  done
}
#    timed -t 12s test_log_stream

# 9. Exit code propagation — should show red exit code
#    timed false

echo "Test functions loaded. Examples:"
echo ""
echo "  timed sleep 3                    # basic timer"
echo "  timed -t 10s sleep 5             # under estimate"
echo "  timed -t 2s sleep 5              # overtime (goes red)"
echo "  timed ls --color /tmp            # color preservation"
echo "  timed -t 5s seq 1 2000           # long output"
echo "  timed -t 30s test_build          # simulated build"
echo "  timed -t 15s test_suite          # test suite with colors"
echo "  timed -t 12s test_log_stream     # fast scrolling log"
echo "  timed false                      # exit code propagation"
