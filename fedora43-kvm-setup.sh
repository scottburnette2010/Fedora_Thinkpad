#!/usr/bin/env bash

set -e

echo "===================================="
echo " Fedora 43 QEMU / KVM Setup Script "
echo "===================================="

if [[ $EUID -eq 0 ]]; then
  echo "Run this script as a normal user (not root)."
  exit 1
fi

echo "Checking CPU virtualization support..."

if egrep -c '(vmx|svm)' /proc/cpuinfo > /dev/null; then
    echo "✔ Virtualization supported by CPU"
else
    echo "❌ Virtualization NOT supported in BIOS/UEFI"
    echo "Enable Intel VT-x or AMD-V in firmware."
    exit 1
fi

echo "Installing virtualization packages..."

sudo dnf install -y @virtualization

echo "Enabling and starting libvirtd..."

sudo systemctl enable --now libvirtd

echo "Adding current user to libvirt group..."

sudo usermod -aG libvirt $USER

echo "Restarting default network..."

sudo virsh net-start default || true
sudo virsh net-autostart default

echo "Verifying installation..."

if sudo virsh list --all > /dev/null; then
    echo "✔ libvirt is working properly"
else
    echo "⚠ libvirt may need a reboot"
fi

echo "===================================="
echo " Install Complete!"
echo " Log out/in OR reboot required."
echo "===================================="
