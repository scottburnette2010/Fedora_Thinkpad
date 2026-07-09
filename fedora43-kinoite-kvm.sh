#!/usr/bin/env bash

set -e

echo "==========================================="
echo " Fedora 43 Kinoite / Atomic KVM Setup "
echo "==========================================="

if [[ $EUID -eq 0 ]]; then
  echo "Run this script as a normal user (not root)."
  exit 1
fi

echo "Checking CPU virtualization support..."

if egrep -c '(vmx|svm)' /proc/cpuinfo > /dev/null; then
    echo "✔ CPU virtualization supported"
else
    echo "❌ Virtualization not enabled in BIOS/UEFI"
    exit 1
fi

echo "Layering virtualization packages with rpm-ostree..."

sudo rpm-ostree install \
    qemu-kvm \
    libvirt \
    virt-install \
    virt-manager \
    bridge-utils \
    edk2-ovmf

echo ""
echo "Packages layered successfully."
echo "A reboot is REQUIRED to apply changes."
echo ""

read -p "Reboot now? (y/N): " reboot_choice

if [[ "$reboot_choice" =~ ^[Yy]$ ]]; then
    systemctl reboot
else
    echo "Please reboot manually when ready."
    exit 0
fi
