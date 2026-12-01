#!/usr/bin/env bash

source "$(dirname "$0")/windows.sh"

IFS='|' read -r focused_id focused_layout focused_ws <<< "$(aerospace list-windows --focused --format '%{window-id}|%{window-layout}|%{workspace}')"
[[ -n $focused_ws ]] || focused_ws=$(aerospace list-workspaces --focused)
last_tiled_file="${TMPDIR:-/tmp}/aerospace-last-tiled-$focused_ws"
previous_focus_file="${TMPDIR:-/tmp}/aerospace-previous-focus-$focused_ws"

workspace_wins() {
  aerospace list-windows --workspace focused --format "$window_format" | classify_windows
}

focus_tiled() {
  local wins last
  wins=$(workspace_wins)
  last=$(cat "$last_tiled_file" 2>/dev/null)
  if [[ -n $last ]] && awk -F'|' -v id="$last" '$2 == id && $6 != "floating" { found = 1 } END { exit !found }' <<< "$wins"; then
    aerospace focus --window-id "$last"
  elif ! aerospace focus --dfs-index 0 2>/dev/null; then
    last=$(awk -F'|' '$1 != "pip" { print $2; exit }' <<< "$wins")
    [[ -n $last ]] && aerospace focus --window-id "$last"
  fi
}

record_focus() {
  local wins previous kind
  [[ -n $focused_id ]] || return 0
  previous=$(cat "$previous_focus_file" 2>/dev/null)
  echo "$focused_id" > "$previous_focus_file"

  if [[ $focused_layout != floating ]]; then
    echo "$focused_id" > "$last_tiled_file"
    return
  fi

  wins=$(workspace_wins)
  kind=$(awk -F'|' -v id="$focused_id" '$2 == id { print $1; exit }' <<< "$wins")
  [[ $kind == pip && -n $previous && $previous != "$focused_id" ]] || return 0
  # Focus lands on a PiP when the focused window closes or leaves; a click on the PiP leaves the previous window in place.
  if ! awk -F'|' -v id="$previous" '$2 == id { found = 1 } END { exit !found }' <<< "$wins"; then
    focus_tiled
  fi
}

toggle_floating() {
  local id
  if [[ $focused_layout == floating ]]; then
    focus_tiled
    return
  fi

  while IFS= read -r id; do
    aerospace focus --window-id "$id"
  done < <(workspace_wins | awk -F'|' '$1 != "pip" && $6 == "floating" { print $2 }' | tail -r)
}

case $1 in
  record)
    record_focus
    exit 0
    ;;
  toggle)
    toggle_floating
    ;;
  *)
    # Directional focus ignoring floating windows has no starting point when a floating window is focused.
    if [[ $focused_layout == floating ]]; then
      focus_tiled
    else
      aerospace focus --ignore-floating "$1"
    fi
    ;;
esac
aerospace move-mouse window-force-center
