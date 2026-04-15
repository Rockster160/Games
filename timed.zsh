#!/usr/bin/env zsh
# timed.zsh — Run a command with a live timer header and optional progress bar.
# Source this file into your .zshrc or load on-demand.

# Parse time specs like "1h30m", "42m", "90s", "1h182s" into total seconds.
_timed_parse_time() {
  local spec="$1" total=0 num=""
  local i ch
  for (( i=1; i<=${#spec}; i++ )); do
    ch="${spec[$i]}"
    case "$ch" in
      [0-9]) num+="$ch" ;;
      h|H) (( total += ${num:-0} * 3600 )); num="" ;;
      m|M) (( total += ${num:-0} * 60 ));   num="" ;;
      s|S) (( total += ${num:-0} ));         num="" ;;
      *) return 1 ;;
    esac
  done
  # Bare number with no suffix → seconds
  (( total += ${num:-0} ))
  echo "$total"
}

# Format seconds into human-readable duration, skipping zero components.
_timed_format_duration() {
  local secs="$1"
  local h m s result=""
  (( h = secs / 3600 ))
  (( m = (secs % 3600) / 60 ))
  (( s = secs % 60 ))
  (( h > 0 )) && result+="${h}h"./spec/services/contacts/merge_spec.rb:21 # Contacts::Merge successful merge fills in blank target attributes from source
rspec ./spec/services/contacts/check_duplicates_spec.rb:327 # Contacts::CheckDuplicates response includes contact details includes contact details in response
rspec ./spec/jobs/contacts/merge_job_spec.rb:2
  (( m > 0 )) && result+="${m}m"
  (( s > 0 || ${#result} == 0 )) && result+="${s}s"
  echo "$result"
}

# Draw the fixed header (rows 1–2). Called with args:
#   $1 = elapsed seconds, $2 = expected seconds (0 if none), $3 = start time string
_timed_draw_header() {
  local elapsed="$1" expected="$2" start_str="$3"
  local cols=$(tput cols)
  local elapsed_fmt=$(_timed_format_duration "$elapsed")
  local row1 row2

  # --- Row 1: timer info ---
  if (( expected > 0 )); then
    local expected_fmt=$(_timed_format_duration "$expected")
    if (( elapsed > expected )); then
      local over=$(( elapsed - expected ))
      local over_fmt=$(_timed_format_duration "$over")
      row1="  ⏱  ${elapsed_fmt} / ~${expected_fmt}  (+${over_fmt})"
    else
      row1="  ⏱  ${elapsed_fmt} / ~${expected_fmt}"
    fi
  else
    row1="  ⏱  ${elapsed_fmt}"
  fi
  row1+="  |  Started: ${start_str}"

  # Choose color: red if over time, otherwise blue
  local color
  if (( expected > 0 && elapsed > expected )); then
    color="\e[97;41m"  # white on red
  else
    color="\e[97;44m"  # white on blue
  fi

  # --- Row 2: progress bar or separator ---
  if (( expected > 0 )); then
    local pct
    if (( elapsed >= expected )); then
      pct=100
    else
      (( pct = elapsed * 100 / expected ))
    fi
    local bar_width=$(( cols - 10 ))  # room for [] + percentage + spaces
    (( bar_width < 10 )) && bar_width=10
    local filled=$(( bar_width * pct / 100 ))
    (( filled > bar_width )) && filled=$bar_width
    local empty=$(( bar_width - filled ))

    local bar="["
    (( filled > 0 )) && bar+="$(printf '█%.0s' {1..$filled})"
    (( empty > 0 ))  && bar+="$(printf '░%.0s' {1..$empty})"
    bar+="]"

    if (( elapsed > expected )); then
      row2=" ${bar} 100%+"
    else
      row2=" ${bar} ${pct}%"
    fi
  else
    row2=" $(printf '─%.0s' {1..$(( cols - 2 ))})"
  fi

  # Atomic draw: save cursor, go to 1,1, draw row1 with \e[K to fill background
  # to end of line (avoids width miscalculation from multi-byte chars), then row2
  printf '\e7\e[1;1H%b%s\e[K\e[0m\e[2;1H\e[0;36m%s\e[K\e[0m\e8' "$color" "$row1" "$row2"
}

# Print a static header line to stdout (for post-run replay into scrollback).
_timed_print_header() {
  local elapsed="$1" expected="$2" start_str="$3"
  local cols=$(tput cols)
  local elapsed_fmt=$(_timed_format_duration "$elapsed")
  local row1

  if (( expected > 0 )); then
    local expected_fmt=$(_timed_format_duration "$expected")
    if (( elapsed > expected )); then
      local over=$(( elapsed - expected ))
      local over_fmt=$(_timed_format_duration "$over")
      row1="  ⏱  ${elapsed_fmt} / ~${expected_fmt}  (+${over_fmt})"
    else
      row1="  ⏱  ${elapsed_fmt} / ~${expected_fmt}"
    fi
  else
    row1="  ⏱  ${elapsed_fmt}"
  fi
  row1+="  |  Started: ${start_str}"

  local color
  if (( expected > 0 && elapsed > expected )); then
    color="\e[97;41m"
  else
    color="\e[97;44m"
  fi

  # Print colored header padded with spaces to fill terminal width
  local pad=$(( cols - ${#row1} - 1 ))
  (( pad < 0 )) && pad=0
  printf '%b%s%*s\e[0m\n' "$color" "$row1" "$pad" ""

  # Print separator/progress bar
  if (( expected > 0 )); then
    local pct
    (( elapsed >= expected )) && pct=100 || (( pct = elapsed * 100 / expected ))
    local bar_width=$(( cols - 10 ))
    (( bar_width < 10 )) && bar_width=10
    local filled=$(( bar_width * pct / 100 ))
    (( filled > bar_width )) && filled=$bar_width
    local empty=$(( bar_width - filled ))
    local bar="["
    (( filled > 0 )) && bar+="$(printf '█%.0s' {1..$filled})"
    (( empty > 0 ))  && bar+="$(printf '░%.0s' {1..$empty})"
    bar+="]"
    if (( elapsed > expected )); then
      printf '\e[0;36m %s 100%%+\e[0m\n' "$bar"
    else
      printf '\e[0;36m %s %d%%\e[0m\n' "$bar" "$pct"
    fi
  else
    printf '\e[0;36m %s\e[0m\n' "$(printf '─%.0s' {1..$(( cols - 2 ))})"
  fi
}

# Main entry point.
timed() {
  # Must be in an interactive terminal
  if [[ ! -t 1 ]]; then
    echo "timed: requires an interactive terminal" >&2
    return 1
  fi

  # Suppress job control messages ([1] PID, [1] done ...)
  setopt local_options no_monitor

  # Parse arguments
  local expected_secs=0
  if [[ "$1" == "-t" ]]; then
    shift
    if [[ -z "$1" ]]; then
      echo "timed: -t requires a time spec (e.g. 1h30m, 42m, 10s)" >&2
      return 1
    fi
    expected_secs=$(_timed_parse_time "$1") || {
      echo "timed: invalid time spec '$1'" >&2
      return 1
    }
    shift
  fi

  if [[ $# -eq 0 ]]; then
    echo "Usage: timed [-t TIME_SPEC] COMMAND [ARGS...]" >&2
    return 1
  fi

  # Temp directory for all artifacts
  local tmpdir=$(mktemp -d "${TMPDIR:-/tmp}/timed.XXXXXX")
  local output_log="$tmpdir/output.log"
  local exit_file="$tmpdir/exit_code"
  local inner_script="$tmpdir/inner.sh"
  local timer_pid_file="$tmpdir/timer.pid"

  # Record start time
  local start_epoch=$EPOCHSECONDS
  local start_str=$(date +%H:%M:%S)

  # Build the inner script
  local cmd_name="$1"
  {
    echo '#!/usr/bin/env zsh'
    if (( $+functions[$cmd_name] )); then
      typeset -f "$cmd_name"
      local invocation="${(q)cmd_name}"
      local arg
      for arg in "${@[2,-1]}"; do
        invocation+=" ${(q)arg}"
      done
      echo "$invocation"
    else
      local invocation=""
      for arg in "$@"; do
        [[ -n "$invocation" ]] && invocation+=" "
        invocation+="${(q)arg}"
      done
      echo "$invocation"
    fi
    echo "echo \$? > ${(q)exit_file}"
  } > "$inner_script"
  chmod +x "$inner_script"

  # Clear screen and draw initial header
  printf '\e[H\e[2J'
  _timed_draw_header 0 "$expected_secs" "$start_str" >/dev/tty

  # Set scroll region to rows 3–LINES
  local lines=$(tput lines)
  printf '\e[3;%dr' "$lines"
  printf '\e[3;1H'

  # WINCH handler
  trap "
    printf '\e[3;%dr' \"\$(tput lines)\" >/dev/tty
    _timed_draw_header \$(( EPOCHSECONDS - $start_epoch )) $expected_secs '$start_str' >/dev/tty
  " WINCH

  # Start background timer — sentinel file must exist before subshell checks it
  local _timed_timer_pid
  touch "$timer_pid_file"
  (
    trap 'exit 0' TERM INT
    while [[ -f "$timer_pid_file" ]]; do
      sleep 1 &
      wait $! 2>/dev/null || exit 0
      [[ -f "$timer_pid_file" ]] || exit 0
      _timed_draw_header $(( EPOCHSECONDS - start_epoch )) "$expected_secs" "$start_str" >/dev/tty 2>/dev/null
    done
  ) &
  _timed_timer_pid=$!

  # Signal trap: embed timer PID so it works even if locals are out of scope
  trap "
    rm -f ${(q)timer_pid_file}
    kill $_timed_timer_pid 2>/dev/null
    wait $_timed_timer_pid 2>/dev/null
    printf '\e[r\e[H\e[2J' >/dev/tty 2>/dev/null
  " INT TERM

  # Run the command via script for pty — use zsh -i so user's .zshrc is sourced
  script -q -F "$output_log" zsh -i "$inner_script"

  # --- Normal exit: cleanup explicitly (locals are in scope here) ---

  # Stop the timer
  rm -f "$timer_pid_file"
  kill "$_timed_timer_pid" 2>/dev/null
  wait "$_timed_timer_pid" 2>/dev/null

  # Capture final elapsed time before any cleanup overhead
  local end_epoch=$EPOCHSECONDS
  local elapsed=$(( end_epoch - start_epoch ))

  # Reset scroll region and clear screen
  printf '\e[r\e[H\e[2J' >/dev/tty 2>/dev/null

  # Replay: frozen header → output → summary (all as normal scrollback)
  _timed_print_header "$elapsed" "$expected_secs" "$start_str"
  [[ -f "$output_log" ]] && tail -n 1000 "$output_log"

  # Read exit code
  local exit_code=1
  [[ -f "$exit_file" ]] && exit_code=$(cat "$exit_file" 2>/dev/null)
  [[ -z "$exit_code" ]] && exit_code=1

  # Print summary
  local elapsed_fmt=$(_timed_format_duration "$elapsed")
  local end_str=$(date +%H:%M:%S)
  local sep=$(printf '%.0s━' {1..42})

  echo ""
  echo "$sep"
  echo "  Started:  $start_str"
  echo "  Ended:    $end_str"
  echo "  Duration: $elapsed_fmt"
  if (( exit_code == 0 )); then
    printf '  Exit:     \e[32m%s\e[0m\n' "$exit_code"
  else
    printf '  Exit:     \e[31m%s\e[0m\n' "$exit_code"
  fi
  if (( expected_secs > 0 )); then
    local expected_fmt=$(_timed_format_duration "$expected_secs")
    if (( elapsed > expected_secs )); then
      local over=$(( elapsed - expected_secs ))
      local over_fmt=$(_timed_format_duration "$over")
      printf '  Expected: ~%s \e[31m(+%s over)\e[0m\n' "$expected_fmt" "$over_fmt"
    elif (( elapsed == expected_secs )); then
      printf '  Expected: ~%s (exact!)\n' "$expected_fmt"
    else
      local under=$(( expected_secs - elapsed ))
      local under_fmt=$(_timed_format_duration "$under")
      printf '  Expected: ~%s \e[32m(%s under)\e[0m\n' "$expected_fmt" "$under_fmt"
    fi
  fi
  echo "$sep"

  # Restore default signal handlers and clean up temp files
  trap - INT TERM WINCH
  rm -rf "$tmpdir"

  return "$exit_code"
}
