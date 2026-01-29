#!/usr/bin/env bash
#
# MultiGH Installer
# Installs multigh to ~/.local/bin
#

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DIR="$HOME/.local/bin"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo "MultiGH Installer"
echo "================="
echo ""

# Check for jq dependency
if ! command -v jq &> /dev/null; then
    echo -e "${YELLOW}Warning:${NC} jq is not installed."
    echo "Install it with: sudo apt install jq"
    echo ""
fi

# Create install directory if needed
if [[ ! -d "$INSTALL_DIR" ]]; then
    echo "Creating $INSTALL_DIR..."
    mkdir -p "$INSTALL_DIR"
fi

# Copy the script
echo "Installing multigh to $INSTALL_DIR..."
cp "$SCRIPT_DIR/multigh" "$INSTALL_DIR/multigh"
chmod +x "$INSTALL_DIR/multigh"

# Check if ~/.local/bin is in PATH
if [[ ":$PATH:" != *":$INSTALL_DIR:"* ]]; then
    echo ""
    echo -e "${YELLOW}Note:${NC} $INSTALL_DIR is not in your PATH."
    echo ""
    echo "Add it by adding this line to your ~/.bashrc or ~/.zshrc:"
    echo ""
    echo "    export PATH=\"\$HOME/.local/bin:\$PATH\""
    echo ""
    echo "Then run: source ~/.bashrc (or restart your terminal)"
fi

echo ""
echo -e "${GREEN}Installation complete!${NC}"
echo ""
echo "Get started with:"
echo "    multigh init"
echo "    multigh add <profile-name>"
echo ""
