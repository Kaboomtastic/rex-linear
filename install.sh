#!/bin/sh
# Install tickets from this folder and add its Rex shortcut (cmd+i). Run it again
# after `git pull` to update. Homebrew users don't need this: see the README.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
bin="$HOME/.local/bin"

mkdir -p "$bin"
cp "$here/bin/tickets" "$bin/tickets"
chmod +x "$bin/tickets"
echo "Installed $bin/tickets ($("$bin/tickets" --version))"
case ":$PATH:" in
  *":$bin:"*) ;;
  *) echo "Add $bin to your PATH to run tickets by name." ;;
esac

"$bin/tickets" shortcut

if ! /usr/bin/security find-generic-password -s tickets-cli-linear >/dev/null 2>&1; then
  echo "Next, sign in to Linear: tickets login"
fi
