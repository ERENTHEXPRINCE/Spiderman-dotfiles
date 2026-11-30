cat <<'EOF' > ~/.arch-dotfiles/install.sh
#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Updating system and installing official packages..."
sudo pacman -Syu --needed - < "$REPO_DIR/pkglist/pacman-explicit.txt"

if ! command -v yay >/dev/null 2>&1; then
  echo "Installing yay..."
  sudo pacman -S --needed --noconfirm base-devel git
  tmp_dir="$(mktemp -d)"
  git clone https://aur.archlinux.org/yay.git "$tmp_dir/yay"
  (cd "$tmp_dir/yay" && makepkg -si --noconfirm)
  rm -rf "$tmp_dir"
fi

if [ -s "$REPO_DIR/pkglist/aur-explicit.txt" ]; then
  echo "Installing AUR packages..."
  yay -S --needed - < "$REPO_DIR/pkglist/aur-explicit.txt"
fi

echo "Copying configs to ~/.config..."
mkdir -p "$HOME/.config"
cp -r "$REPO_DIR/config/." "$HOME/.config/"

echo "Setup complete!"
EOF
