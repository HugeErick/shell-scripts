#!/usr/bin/env bash
session="$1"
target_pane="$2"

path=$(tmux list-panes -s -t "$session" -F '#{pane_current_path}' | head -n1)

tmux send-keys -t "$target_pane" "cd '$path'" Enter
