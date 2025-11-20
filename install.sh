#!/bin/bash
# One-Command Installer for Merged Caelestia + Omarchy Dotfiles

set -e

REPO_URL="https://github.com/YOUR_USERNAME/omartia-dots" # User will replace this
DOTS_DIR="$HOME/.omartia-dots"
CONFIG_DIR="$HOME/.config"
LOCAL_BIN="$HOME/.local/bin"

echo "✨ Installing Omartia Dotfiles..."

# 1. Clone Repository (if not already running from it)
if [ ! -d "$DOTS_DIR" ]; then
    echo "📂 Cloning repository to $DOTS_DIR..."
    git clone "$REPO_URL" "$DOTS_DIR"
    cd "$DOTS_DIR"
else
    echo "📂 Repository already exists at $DOTS_DIR"
    cd "$DOTS_DIR"
fi

# 2. Install Dependencies (Caelestia Shell)
if ! command -v caelestia &> /dev/null; then
    echo "🛠️  Installing Caelestia Shell..."
    # Install build deps if missing (Arch)
    if command -v pacman &> /dev/null; then
        sudo pacman -S --noconfirm cmake qt6-base qt6-declarative qt6-svg git base-devel
    fi
    
    # Clone and build
    git clone https://github.com/caelestia-dots/shell.git /tmp/caelestia-shell
    cd /tmp/caelestia-shell
    mkdir -p build && cd build
    cmake ..
    make
    sudo make install
    cd "$DOTS_DIR"
else
    echo "✅ Caelestia Shell is already installed."
fi

# 3. Link Configs
echo "🔗 Linking configuration files..."
mkdir -p "$CONFIG_DIR"
mkdir -p "$LOCAL_BIN"
mkdir -p "$HOME/.local/share/omarchy/bin"
mkdir -p "$HOME/.local/share/omarchy/themes"

link_config() {
    local src="$1"
    local dest="$2"
    
    if [ -e "$dest" ]; then
        echo "   ⚠️  Backing up existing $dest..."
        mv "$dest" "$dest.backup.$(date +%s)"
    fi
    
    echo "   ➡️  Linking $src to $dest"
    ln -s "$src" "$dest"
}

link_config "$DOTS_DIR/hypr" "$CONFIG_DIR/hypr"
link_config "$DOTS_DIR/waybar" "$CONFIG_DIR/waybar"
link_config "$DOTS_DIR/walker" "$CONFIG_DIR/walker"
link_config "$DOTS_DIR/bin" "$HOME/.local/share/omarchy/bin"
link_config "$DOTS_DIR/themes" "$HOME/.local/share/omarchy/themes"

# 4. Link Scripts to PATH
echo "📜 Linking scripts to PATH..."
chmod +x "$DOTS_DIR/bin/"*
for script in "$DOTS_DIR/bin/"*; do
    script_name=$(basename "$script")
    ln -sf "$script" "$LOCAL_BIN/$script_name"
done

# 5. Install Additional Apps (Discord, Spotify, Zed)
echo "📦 Installing additional applications..."

install_pkg() {
    if command -v yay &> /dev/null; then
        yay -S --noconfirm "$1"
    elif command -v paru &> /dev/null; then
        paru -S --noconfirm "$1"
    else
        sudo pacman -S --noconfirm "$1"
    fi
}

# Discord
echo "   - Discord"
install_pkg discord

# Zed IDE (zed in extra)
echo "   - Zed IDE"
install_pkg zed

# Spotify (spotify-launcher in extra, or spotify in AUR)
echo "   - Spotify"
# Try spotify-launcher first as it's in official repos
if pacman -Ss spotify-launcher &> /dev/null; then
    install_pkg spotify-launcher
else
    install_pkg spotify
fi

echo "🎉 Installation Complete!"
echo "Please restart Hyprland (Log out and Log in)."
