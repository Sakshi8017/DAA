#!/bin/bash

# Ensure we exit on errors
set -e

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

echo "=============================================="
echo "  Temporal Disaster Navigator - macOS/Linux Build"
echo "=============================================="

# Detect OS
OS_NAME=$(uname -s)

if [ "$OS_NAME" = "Darwin" ]; then
    echo "[INFO] macOS detected."
    
    # Check if brew is installed
    if command -v brew >/dev/null 2>&1; then
        echo "[CHECK] Homebrew found."
    else
        echo "[ERROR] Homebrew is not installed. Please install Homebrew and raylib, or install raylib manually."
        exit 1
    fi

    # Check if raylib is installed
    if brew list raylib >/dev/null 2>&1 || brew info raylib >/dev/null 2>&1; then
        echo "[CHECK] Raylib found via Homebrew."
    else
        echo "[INFO] Raylib is not installed. Installing raylib via Homebrew..."
        brew install raylib
    fi
    
    # Paths for homebrew on Apple Silicon and Intel
    if [ -d "/opt/homebrew" ]; then
        BREW_PREFIX="/opt/homebrew"
    else
        BREW_PREFIX="/usr/local"
    fi
    
    INCLUDE_PATH="-I$BREW_PREFIX/include"
    LIB_PATH="-L$BREW_PREFIX/lib"
    LINK_FLAGS="-lraylib -framework OpenGL -framework Cocoa -framework IOKit -framework CoreVideo"
else
    echo "[INFO] Linux detected."
    # For Linux, check package manager or typical paths
    INCLUDE_PATH=""
    LIB_PATH=""
    LINK_FLAGS="-lraylib -lGL -lm -lpthread -ldl -lrt -lX11"
    
    echo "[INFO] Ensuring raylib dependencies are available. (Note: You might need to install 'libraylib-dev' on Ubuntu/Debian)"
fi

echo ""
echo "Select build target:"
echo "1) Compile and run Raylib GUI visualizer (raylib_viz.c)"
echo "2) Compile and run Terminal CLI visualizer (hazard_pathfinding.c)"
read -p "Enter selection (1 or 2): " SELECTION

if [ "$SELECTION" = "2" ]; then
    echo "🔨 Compiling Terminal CLI Simulation..."
    gcc hazard_pathfinding.c -o hazard_pathfinding
    echo "✅ Build Successful! Starting Terminal Simulation..."
    sleep 1
    ./hazard_pathfinding
else
    echo "🔨 Compiling Raylib GUI Simulation..."
    gcc raylib_viz.c -o raylib_viz $INCLUDE_PATH $LIB_PATH $LINK_FLAGS
    echo "✅ Build Successful! Starting GUI Simulation..."
    sleep 1
    ./raylib_viz
fi
