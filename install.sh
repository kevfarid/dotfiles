#!/usr/bin/env bash

export DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="$HOME/.config"

SCRIPTS_DIR="$DOTFILES/setup"

echo "Setting up dotfiles..."
echo ""

source "$SCRIPTS_DIR/symlinks.sh"
source "$SCRIPTS_DIR/omniwm.sh"
source "$SCRIPTS_DIR/fish.sh"
source "$SCRIPTS_DIR/tmux.sh"

echo ""
echo "Done."
