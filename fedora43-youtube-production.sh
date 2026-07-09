#!/usr/bin/env bash

set -e

echo "=========================================="
echo " Fedora 43 Full YouTube Production Stack "
echo "=========================================="

if [[ $EUID -eq 0 ]]; then
  echo "Run this script as a normal user."
  exit 1
fi

echo "Installing system dependencies..."

sudo dnf install -y \
  flatpak \
  git \
  unzip \
  tar \
  xz \
  alsa-lib \
  libxcrypt-compat \
  mesa-libGLU \
  libcurl \
  libcurl-devel \
  mesa-libGL \
  mesa-dri-drivers

echo "Configuring Flathub..."

if ! flatpak remote-list | grep -q flathub; then
  flatpak remote-add --if-not-exists flathub \
    https://flathub.org/repo/flathub.flatpakrepo
fi

flatpak update -y

echo "Installing Creator Applications..."

flatpak install -y flathub \
  com.obsproject.Studio \
  org.kde.kdenlive \
  org.audacityteam.Audacity \
  org.videolan.VLC \
  fr.handbrake.ghb \
  org.gimp.GIMP \
  org.localsend.localsend_app

echo "Applying performance overrides..."

flatpak override com.obsproject.Studio --user --device=all --filesystem=home
flatpak override org.kde.kdenlive --user --filesystem=home
flatpak override org.audacityteam.Audacity --user --filesystem=home

echo "Looking for DaVinci Resolve installer..."

RESOLVE_ZIP=$(ls DaVinci_Resolve_*Linux*.zip 2>/dev/null || true)

if [[ -n "$RESOLVE_ZIP" ]]; then
    echo "Found $RESOLVE_ZIP"
    unzip "$RESOLVE_ZIP"
    RESOLVE_RUN=$(ls DaVinci_Resolve_*Linux.run)
    sudo bash "$RESOLVE_RUN"
else
    echo "DaVinci installer not found."
    echo "Download from Blackmagic Design and re-run this script."
fi

echo "=========================================="
echo " Install Complete!"
echo " Reboot recommended (especially for NVIDIA)."
echo "=========================================="


sudo dnf install akmod-nvidia xorg-x11-drv-nvidia-cuda
sudo reboot




