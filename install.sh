#!/usr/bin/env bash
set -euo pipefail

# --- Configuration Variables ---
CRT_OUTPUT="DP-2"                # Change after checking `wlr-randr`
CRT_MODE="1600x1200@75hz"         # Target resolution/refresh for no-EDID CRT
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> [1/8] Optimizing pacman & makepkg..."
# Enable parallel downloads & color in pacman
sudo sed -i 's/^#Color/Color/' /etc/pacman.conf
sudo sed -i 's/^#ParallelDownloads.*/ParallelDownloads = 10/' /etc/pacman.conf
# Enable multilib (needed for Steam, Wine, lib32-gamemode)
sudo sed -i '/^#\[multilib\]/,/^#Include/ s/^#//' /etc/pacman.conf
# Disable debug packages in makepkg so yay stops building *-debug
sudo sed -i 's/ debug/ !debug/g' /etc/makepkg.conf

echo "==> [2/8] Updating system and installing base build tools..."
sudo pacman -Syu --noconfirm git base-devel stow

echo "==> [3/8] Installing official repository packages..."
sudo pacman -S --needed --noconfirm - < "$REPO_DIR/pkglist.txt"

echo "==> [4/8] Installing yay (AUR helper)..."
if ! command -v yay &> /dev/null; then
    git clone https://archlinux.org /tmp/yay
    (cd /tmp/yay && makepkg -si --noconfirm)
    rm -rf /tmp/yay
fi

echo "==> [5/8] Installing AUR packages..."
yay -S --needed --noconfirm - < "$REPO_DIR/aurlist.txt"

echo "==> [6/8] Configuring NVIDIA DRM modesetting & GRUB..."
if [ -f /etc/default/grub ]; then
    # Add nvidia-drm.modeset=1 and fbdev=1 for Wayland/wlroots compatibility
    if ! grep -q "nvidia-drm.modeset=1" /etc/default/grub; then
        sudo sed -i 's/GRUB_CMDLINE_LINUX_DEFAULT="\([^"]*\)"/GRUB_CMDLINE_LINUX_DEFAULT="\1 nvidia-drm.modeset=1 nvidia-drm.fbdev=1"/' /etc/default/grub
    fi
    sudo grub-mkconfig -o /boot/grub/grub.cfg
fi

# Ensure NVIDIA modules load early in initramfs
if ! grep -q "nvidia_drm" /etc/mkinitcpio.conf; then
    sudo sed -i 's/^MODULES=(\([^)]*\))/MODULES=(\1 nvidia nvidia_modeset nvidia_uvm nvidia_drm)/' /etc/mkinitcpio.conf
    sudo mkinitcpio -P
fi

echo "==> [7/8] Configuring greetd (tuigreet -> steppewm) & services..."
sudo mkdir -p /etc/greetd
sudo tee /etc/greetd/config.toml > /dev/null << 'EOF'
[terminal]
vt = 1

[default_session]
command = "tuigreet --time --remember --cmd steppewm"
user = "greeter"
EOF

sudo systemctl enable greetd.service
sudo systemctl enable NetworkManager.service
sudo systemctl enable bluetooth.service
sudo systemctl enable cups.service
sudo systemctl enable tailscaled.service
sudo systemctl enable docker.service
sudo systemctl enable ufw.service
sudo systemctl enable systemd-zram-setup@zram0.service || true

# Add current user to docker, libvirt, and wireshark groups
sudo usermod -aG docker,libvirt,wireshark "$USER"

echo "==> [8/8] Setting up SteppeWM defaults, themes, and dotfiles..."
mkdir -p "$HOME/.config/steppewm"

# Copy default SteppeWM config if you haven't stowed your own yet
if [ ! -f "$REPO_DIR/dotfiles/.config/steppewm/config.lua" ] && [ -f /usr/share/steppewm/config.lua ]; then
    cp /usr/share/steppewm/config.lua "$HOME/.config/steppewm/config.lua"
fi

# Convert IceWM themes (including extra themes) for SteppeWM
if command -v icewm2steppewm.py &> /dev/null; then
    icewm2steppewm.py --all || true
fi

# Create a helper script for SteppeWM autostart (XWayland, PCManFM-Qt desktop, CRT mode, Dunst)
cat << EOF > "$HOME/.config/steppewm/autostart.sh"
#!/usr/bin/env bash
xwayland-satellite &
dunst &
/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1 &
pcmanfm-qt --desktop &
# Force custom resolution/refresh on the no-EDID CRT
wlr-randr --output "$CRT_OUTPUT" --custom-mode "$CRT_MODE" || true
EOF
chmod +x "$HOME/.config/steppewm/autostart.sh"

# Stow dotfiles if directory exists and has files
if [ -d "$REPO_DIR/dotfiles" ] && [ "$(ls -A "$REPO_DIR/dotfiles")" ]; then
    stow -v -d "$REPO_DIR" -t "$HOME" dotfiles
fi

# Set Zsh as default shell
if [ "$SHELL" != "/usr/bin/zsh" ]; then
    chsh -s /usr/bin/zsh
fi

echo "========================================================"
echo " Setup complete! Reboot now to boot into greetd/SteppeWM."
echo " After first login, run 'wlr-randr' to verify your CRT"
echo " output name and update CRT_OUTPUT in autostart.sh."
echo "========================================================"
