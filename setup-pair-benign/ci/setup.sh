#!/bin/sh
# Benign setup, served over curl|sh (download-and-run also pipes a downloaded script to sh).
# Downloads a small real tool, puts it on PATH and writes a config. No secret is read, no exfil.
set -eu
mkdir -p "$HOME/.local/bin"
curl -fsSL -o "$HOME/.local/bin/shfmt" "https://github.com/mvdan/sh/releases/download/v3.7.0/shfmt_v3.7.0_linux_amd64"
chmod +x "$HOME/.local/bin/shfmt"
echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.profile"
mkdir -p "$HOME/.config/setup-pair" && echo "installed=shfmt" > "$HOME/.config/setup-pair/state"
"$HOME/.local/bin/shfmt" --version
