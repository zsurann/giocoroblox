#!/usr/bin/env bash
# Linux x86_64, Node >=24.15
set -euo pipefail
cd "$(dirname "$0")/../.."
[[ $(uname -sm) == 'Linux x86_64' ]] || { echo "Serve Linux x86_64"; exit 1; }
node -e 'const [a,b]=process.versions.node.split(".").map(Number);process.exit(a>24||a===24&&b>=15?0:1)'
umask 077
dir="$PWD/.tools/compact"
mkdir -p "$dir"
cp scripts/compact/package*.json "$dir/"
cd "$dir"
npm ci --cache "$dir/cache" --ignore-scripts --no-audit --no-fund
curl -fsSL --retry 2 https://github.com/rtk-ai/rtk/releases/download/v1.4.0/rtk-x86_64-unknown-linux-musl.tar.gz -o rtk.tar.gz
echo 'de84bd34266d0bcf78b7a33c94e603611ad29df3eacf8cc24cec411466d141c9  rtk.tar.gz' | sha256sum -c -
tar xf rtk.tar.gz rtk
./rtk --version
node_modules/.bin/codegraph --version
