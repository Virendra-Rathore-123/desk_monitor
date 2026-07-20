#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

INSTALL_YOLO=false
for arg in "$@"; do
  case "$arg" in
    --yolo) INSTALL_YOLO=true ;;
    -h|--help)
      echo "Usage: ./setup.sh [--yolo]"
      echo "  default  lightweight install (OpenCV HOG, ~50MB)"
      echo "  --yolo   also install YOLO/PyTorch (~800MB)"
      exit 0
      ;;
  esac
done

echo "==> Desk Monitor Detection Service Setup"
echo

if ! command -v python3 &>/dev/null; then
  echo "ERROR: python3 not found. Install Python 3.8+ first."
  exit 1
fi

PYTHON_VERSION=$(python3 -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")')
echo "Found Python $PYTHON_VERSION"

if ! python3 -c "import venv" 2>/dev/null; then
  echo "ERROR: python3-venv is not installed."
  echo "Run:  sudo apt install python${PYTHON_VERSION}-venv python3-pip"
  exit 1
fi

if ! python3 -m venv /tmp/desk_monitor_venv_test 2>/dev/null; then
  echo "ERROR: Cannot create virtual environment (ensurepip missing)."
  echo "Run:  sudo apt install python${PYTHON_VERSION}-venv python3-pip"
  rm -rf /tmp/desk_monitor_venv_test 2>/dev/null || true
  exit 1
fi
rm -rf /tmp/desk_monitor_venv_test

if [ -d "venv" ] && [ ! -f "venv/bin/activate" ]; then
  echo "Removing incomplete venv from previous attempt..."
  rm -rf venv
fi

if [ ! -f "venv/bin/activate" ]; then
  echo "Creating virtual environment..."
  python3 -m venv venv
fi

# shellcheck disable=SC1091
source venv/bin/activate

echo "Upgrading pip..."
pip install --upgrade pip

PIP_OPTS=(--default-timeout=300 --retries=5)

echo "Installing lightweight dependencies (~50MB)..."
pip install "${PIP_OPTS[@]}" -r requirements.txt

if [ "$INSTALL_YOLO" = true ]; then
  echo "Installing YOLO/PyTorch (~800MB, may take several minutes)..."
  pip install "${PIP_OPTS[@]}" -r requirements-yolo.txt
  echo "Set DETECTOR=yolo in .env"
else
  echo "Using OpenCV HOG detector (no PyTorch). For YOLO later: ./setup.sh --yolo"
fi

if [ ! -f ".env" ]; then
  cp .env.example .env
  echo "Created .env from .env.example"
fi

echo
echo "Setup complete! Run:  ./run.sh"
