#!/usr/bin/env bash
# PostToolUse: run alejandra on any .nix file Claude just edited or wrote.
file=$(jq -r '.tool_input.file_path // empty')
[[ $file == *.nix && -f $file ]] || exit 0

if ! out=$(alejandra -q "$file" 2>&1); then
  # alejandra fails on a parse error, so let Claude see it and fix the file
  echo "alejandra failed on $file:" >&2
  echo "$out" >&2
  exit 2
fi
exit 0
