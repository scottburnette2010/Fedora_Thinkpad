#!/usr/bin/env bash

set -e

echo "============================================"
echo " Fedora 43 Kinoite / Atomic Creator Setup "
echo "============================================"

if [[ $EUID -eq 0 ]]; then
  echo "Run as normal user, not root."
  exit 1
fi

echo "Configuring Flatpak + Flathub..."

if ! flatpak remote-list | grep -q flathub; then
  flatpak remote-add --if-not-exists flathub \
    https://flathub.org/repo/flathub.flatpakrepo
fi

flatpak update -y

echo "Installing Creator Flatpaks..."

flatpak install -y flathub \
  com.obsproject.Studio \
  org.videolan.VLC \
  org.gimp.GIMP \
  fr.handbrake.ghb \
  org.localsend.localsend_app

echo "Applying Flatpak performance overrides..."

flatpak override com.obsproject.Studio \
  --user \
  --device=all \
  --filesystem=home \
  --filesystem=xdg-videos

echo "Installing distrobox & toolbox (layered once)..."
sudo rpm-ostree install distrobox toolbox
sudo systemctl reboot
