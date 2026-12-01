#!/usr/bin/env bash

# Workspace switches fire this script concurrently; overlapping runs fight over the same windows.
if [[ -z $MOVE_PIP_LOCKED ]]; then
  MOVE_PIP_LOCKED=1 exec lockf -t 10 "${TMPDIR:-/tmp}/aerospace-move-pip.lock" "$0" "$@"
fi

source "$(dirname "$0")/windows.sh"

ws=${1:-$(aerospace list-workspaces --focused)}
target_mon=$(aerospace list-workspaces --all --format '%{workspace}|%{monitor-id}' | awk -F'|' -v ws="$ws" '$1 == ws { print $2; exit }')

# PiP windows float above everything; utility windows must be focused to be raised above tiled windows.
to_raise=()
while IFS='|' read -r kind win_id win_app win_mon win_ws win_layout _win_title; do
  [[ $kind == pip || $kind == utility ]] || continue
  [[ $win_app != Arc ]] || continue
  [[ $win_mon == "$target_mon" && $win_ws != "$ws" ]] || continue

  aerospace move-node-to-workspace --window-id "$win_id" "$ws"
  [[ $win_layout == floating ]] || aerospace layout floating --window-id "$win_id"
  [[ $kind == utility ]] && to_raise+=("$win_id")
done < <(aerospace list-windows --all --format "$window_format" | classify_windows)

for win_id in "${to_raise[@]}"; do
  [[ $(aerospace list-workspaces --focused) == "$ws" ]] || break
  aerospace focus --window-id "$win_id"
done
