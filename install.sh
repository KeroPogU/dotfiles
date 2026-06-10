#!/bin/bash
set -e

DOTFILES_REPO="https://github.com/KeroPogU/dotfiles"
DOTFILES_DIR="$HOME/dotfiles"

echo "==> Starting dotfiles install"

# --- yay ---
if ! command -v yay &>/dev/null; then
    echo "==> Installing yay"
    sudo pacman -S --needed git base-devel
    git clone https://aur.archlinux.org/yay.git /tmp/yay-install
    cd /tmp/yay-install && makepkg -si --noconfirm
    cd "$HOME"
fi

# --- pacman & AUR packages ---
echo "==> Installing packages"
grep -v '^\s*#' "$DOTFILES_DIR/packages/pacman.txt" | grep -v '^\s*$' | yay -S --needed --noconfirm -
grep -v '^\s*#' "$DOTFILES_DIR/packages/aur.txt"    | grep -v '^\s*$' | yay -S --needed --noconfirm -

# --- GPU drivers ---
echo "==> Detecting GPU"
if lspci | grep -qi "amd\|radeon"; then
    echo "  AMD GPU detected"
    yay -S --needed --noconfirm vulkan-radeon xf86-video-amdgpu
fi
if lspci | grep -qi "intel.*graphics\|graphics.*intel"; then
    echo "  Intel GPU detected"
    yay -S --needed --noconfirm vulkan-intel intel-media-driver libva-intel-driver
fi
if lspci | grep -qi "nvidia"; then
    echo "  NVIDIA GPU detected"
    yay -S --needed --noconfirm nvidia nvidia-utils nvidia-settings
fi

# --- npm globals ---
echo "==> Installing npm packages"
mkdir -p "$HOME/.npm-global"
npm config set prefix "$HOME/.npm-global"
npm install -g @anthropic-ai/claude-code

# --- dotfiles ---
if [ ! -d "$DOTFILES_DIR" ]; then
    echo "==> Cloning dotfiles"
    git clone "$DOTFILES_REPO" "$DOTFILES_DIR"
fi

echo "==> Stowing configs"
if ! command -v stow &>/dev/null; then
    yay -S --needed --noconfirm stow
fi
# --adopt moves any existing files into the repo before symlinking, avoiding conflicts
stow --adopt -d "$DOTFILES_DIR" -t "$HOME" config
# restore repo state in case --adopt pulled in local differences
git -C "$DOTFILES_DIR" restore .

# --- default shell ---
echo "==> Setting fish as default shell"
chsh -s /usr/bin/fish

# --- systemd services ---
echo "==> Enabling services"
sudo systemctl enable --now bluetooth
sudo systemctl enable --now cups
sudo systemctl enable --now ufw
sudo systemctl enable sddm
sudo systemctl enable opentabletdriver 2>/dev/null || true

echo ""
echo "==> Done. Log out and back in (or reboot) to apply everything."
