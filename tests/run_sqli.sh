#!/usr/bin/env bash
# Run the bind SQL-injection proof inside a pinned Python image (stdlib sqlite3
# demonstrates the injection and the parameterized query).
set -uo pipefail

cd "$(dirname "$0")/.." || exit 1
docker run --rm -v "$PWD":/w -w /w python:3.12-slim python3 -I tests/test_bind.py
