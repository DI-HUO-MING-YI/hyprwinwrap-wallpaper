#!/bin/bash
# Build and install script for hyprwinwrap-wallpaper plugin
# Modified hyprwinwrap that renders at RENDER_POST_WALLPAPER layer
# This allows Wallpaper Engine windows to appear below waybar

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_NAME="hyprwinwrap-wallpaper"
HYPRPM_CACHE="/var/cache/hyprpm/$USER/hyprland-plugins"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}Building $PLUGIN_NAME...${NC}"

# Check if hyprland headers are available
if ! pkg-config --exists hyprland; then
    echo -e "${RED}Error: hyprland development headers not found${NC}"
    echo "Make sure hyprpm has updated headers: hyprpm update"
    exit 1
fi

cd "$SCRIPT_DIR"

# Compile using make (same as official hyprwinwrap)
make clean 2>/dev/null || true
make

if [ ! -f "hyprwinwrap.so" ]; then
    echo -e "${RED}Build failed!${NC}"
    exit 1
fi

echo -e "${GREEN}Build successful!${NC}"

# Installation options
echo ""
echo -e "${YELLOW}Installation options:${NC}"
echo "1) Replace hyprpm's hyprwinwrap (recommended - uses hyprpm reload)"
echo "2) Install as separate plugin (manual loading)"
echo "3) Don't install, just build"
echo ""
read -p "Choose option [1/2/3]: " choice

case $choice in
    1)
        echo -e "${YELLOW}Replacing hyprpm hyprwinwrap...${NC}"
        if [ -d "$HYPRPM_CACHE" ]; then
            # Backup original
            if [ -f "$HYPRPM_CACHE/hyprwinwrap.so" ] && [ ! -f "$HYPRPM_CACHE/hyprwinwrap.so.orig" ]; then
                sudo cp "$HYPRPM_CACHE/hyprwinwrap.so" "$HYPRPM_CACHE/hyprwinwrap.so.orig"
                echo "Backed up original to hyprwinwrap.so.orig"
            fi
            # Install modified version
            sudo cp hyprwinwrap.so "$HYPRPM_CACHE/hyprwinwrap.so"
            echo -e "${GREEN}Installed to $HYPRPM_CACHE/hyprwinwrap.so${NC}"
            echo ""
            echo "Now run: hyprpm reload"
        else
            echo -e "${RED}hyprpm cache not found at $HYPRPM_CACHE${NC}"
            echo "Make sure hyprwinwrap is installed via hyprpm first"
            exit 1
        fi
        ;;
    2)
        PLUGIN_DIR="$HOME/.local/share/hyprland/plugins"
        mkdir -p "$PLUGIN_DIR"
        cp hyprwinwrap.so "$PLUGIN_DIR/$PLUGIN_NAME.so"
        echo -e "${GREEN}Installed to $PLUGIN_DIR/$PLUGIN_NAME.so${NC}"
        echo ""
        echo "Add to hyprland.conf:"
        echo "  plugin = $PLUGIN_DIR/$PLUGIN_NAME.so"
        ;;
    3)
        echo "Build complete. Plugin at: $SCRIPT_DIR/hyprwinwrap.so"
        ;;
    *)
        echo "Invalid option"
        exit 1
        ;;
esac

echo ""
echo -e "${GREEN}Hyprland config example:${NC}"
echo ""
echo "plugin {"
echo "    hyprwinwrap {"
echo "        # Match Wallpaper Engine's WorkerW window by title"
echo "        title = WineWallpaper"
echo "    }"
echo "}"
