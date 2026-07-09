#!/usr/bin/env bash

set -e

echo "=============================="
echo " Fedora 43 Flatpak App Setup "
echo "=============================="

# Ensure script is not run as root
if [[ $EUID -eq 0 ]]; then
  echo "Please run this script as a normal user (not root)."
  exit 1
fi

# Install Flatpak if missing
if ! command -v flatpak &> /dev/null; then
  echo "Installing Flatpak..."
  sudo dnf install -y flatpak
else
  echo "Flatpak already installed."
fi

# Add Flathub repo if not already added
if ! flatpak remote-list | grep -q flathub; then
  echo "Adding Flathub repository..."
  flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
else
  echo "Flathub already configured."
fi

echo "Updating Flatpak..."
flatpak update -y

echo "Installing applications..."

flatpak install -y flathub \
  com.obsproject.Studio \
  org.videolan.VLC \
  org.gimp.GIMP \
  org.mozilla.Thunderbird \
  fr.handbrake.ghb \
  org.localsend.localsend_app \
  com.visualstudio.code

echo "=============================="
echo " Installation Complete!"
echo " You may need to log out/in "
echo "=============================="
