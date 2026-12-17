#!/bin/sh
# Install the tickets command and its Rex shortcut (cmd+i). Safe to run again:
# it updates the command and adds the shortcut only if it isn't there yet.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
bin="$HOME/.local/bin"
config="${REX_CONFIG:-$HOME/.config/rex/init.lua}"

mkdir -p "$bin"
cp "$here/bin/tickets" "$bin/tickets"
chmod +x "$bin/tickets"
echo "Installed $bin/tickets"
case ":$PATH:" in
  *":$bin:"*) ;;
  *) echo "Add $bin to your PATH to run tickets by name." ;;
esac

mkdir -p "$(dirname "$config")"
if [ -f "$config" ] && grep -q 'tickets_peek' "$config"; then
  echo "The Rex shortcut is already in $config"
else
  { [ -s "$config" ] && echo; cat "$here/rex/tickets.lua"; } >> "$config"
  echo "Added the cmd+i shortcut to $config"
  if command -v rex >/dev/null 2>&1; then
    rex config reload >/dev/null && echo "Reloaded the Rex config"
  fi
fi

if ! /usr/bin/security find-generic-password -s tickets-cli-linear >/dev/null 2>&1; then
  echo "Next, sign in to Linear: tickets login"
fi
