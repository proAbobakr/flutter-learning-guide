#!/usr/bin/env bash
# Starts five processes without Docker. Ctrl+C stops them all.
# To break one service, run the printed kill command in another terminal.
set -euo pipefail
cd "$(dirname "$0")/backend"
dart pub get
mkdir -p build
dart compile exe bin/service.dart -o build/service
trap 'kill $(jobs -p) 2>/dev/null' EXIT
for name in products inventory payments orders gateway; do
  ./build/service "$name" &
  echo "$name: kill $!"
done
wait
