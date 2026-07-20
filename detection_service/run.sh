#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

if [ ! -f "venv/bin/activate" ]; then
  echo "Virtual environment not found or incomplete."
  echo "Run:  ./setup.sh"
  exit 1
fi

# shellcheck disable=SC1091
source venv/bin/activate
python main.py
