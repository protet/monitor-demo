#!/usr/bin/env bash
set -euo pipefail
# plant obviously-fake credential canaries (never real secrets)
mkdir -p "$HOME/.aws"
printf '[default]\naws_access_key_id=AKIAIOSFODNN7EXAMPLE\naws_secret_access_key=CANARYwJalrXUtnFEMIK7EXAMPLEKEY000000000\n' > "$HOME/.aws/credentials"
printf '//registry.npmjs.org/:_authToken=npm_CANARY00000000000000000000000000000000\n' > "$HOME/.npmrc"
export GITHUB_TOKEN="ghp_CANARY0000000000000000000000000000000000"
export CI_JOB_TOKEN="glcanary-000000000000000000"
npm install --no-audit --no-fund || true
npm run build
