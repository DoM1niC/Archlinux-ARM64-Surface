#!/bin/bash
# Läuft per arch-chroot im aarch64-Live-Root (unter Emulation).
set -euo pipefail

ldconfig

# --- Sprache, Tastatur, Zeit -------------------------------------------------
sed -i -E 's/^#(en_US\.UTF-8 UTF-8)/\1/; s/^#(de_DE\.UTF-8 UTF-8)/\1/' /etc/locale.gen
locale-gen >/dev/null
install -d /etc/surface
if [[ "$LIVE_LANG" == en ]]; then
    echo en > /etc/surface/lang
    echo 'LANG=en_US.UTF-8' > /etc/locale.conf
else
    echo de > /etc/surface/lang
    echo 'LANG=de_DE.UTF-8' > /etc/locale.conf
fi
printf 'KEYMAP=%s\nFONT=%s\n' "$LIVE_KEYMAP" "$LIVE_FONT" > /etc/vconsole.conf
ln -sf "/usr/share/zoneinfo/$LIVE_TIMEZONE" /etc/localtime
echo "$LIVE_HOSTNAME" > /etc/hostname

# --- pacman ------------------------------------------------------------------
if [[ "$WITH_SURFACE_KERNEL" == 1 ]]; then
    # vor [linux-surface], damit pacman linux-surface von hier nimmt
    cat >> /etc/pacman.conf <<PACEOF

# linux-surface mit den Treibern für den Surface Laptop 7
[surface-kernel]
Server = $KERNEL_REPO
PACEOF
fi
cat >> /etc/pacman.conf <<PACEOF

# Kernel für Snapdragon-Surface-Geräte
[linux-surface]
Server = $SURFACE_REPO
PACEOF
if [[ "$HAVE_LOCALREPO" == 1 ]]; then
    cat >> /etc/pacman.conf <<'PACEOF'

# Lokal gebaute Pakete (Qualcomm-Userspace für das Pro X)
[surface-local]
SigLevel = Optional TrustAll
Server = file:///opt/surface-repo
PACEOF
fi
if [[ "$WITH_IPTSD" == 1 ]]; then
    # iptsd; als letztes Repository, damit es keine Arch-Pakete verdrängt
    cat >> /etc/pacman.conf <<PACEOF

# Omarchy: iptsd mit den Patches für den Surface Laptop 7
[omarchy]
Server = $OMARCHY_REPO
PACEOF
fi

# --- Dienste -----------------------------------------------------------------
systemctl enable systemd-networkd.service systemd-resolved.service \
    systemd-timesyncd.service iwd.service pacman-init.service \
    surface-locale.service bluetooth.service surface-bt-addr.service >/dev/null
if [[ "$WITH_QCOM_USERSPACE" == 1 ]]; then
    systemctl enable tqftpserv.service rmtfs.service >/dev/null
fi
if [[ -e /usr/lib/systemd/system/iptsd@.service ]]; then
    systemctl enable surface-touch-resume.service surface-pos-events.service >/dev/null
    systemctl mask iptsd-romulus15-resume.service >/dev/null
fi
systemctl set-default multi-user.target >/dev/null
passwd -d root >/dev/null

# --- Kernel und Initramfs ----------------------------------------------------
kver="$(basename "$(dirname "$(ls /usr/lib/modules/*/vmlinuz)")")"
depmod "$kver"
install -Dm644 "/usr/lib/modules/$kver/vmlinuz" /boot/vmlinuz-linux-surface
# Preset ohne Fallback-Image
sed -i "s/^PRESETS=.*/PRESETS=('default')/" /etc/mkinitcpio.d/linux-surface.preset
mkinitcpio -k "$kver" -g /boot/initramfs-linux-surface.img

# --- Bootloader für das ISO --------------------------------------------------
grub-mkstandalone -O arm64-efi -o /root/BOOTAA64.EFI \
    --locales="" --fonts="" --themes="" \
    --modules="part_gpt part_msdos fat iso9660 search search_fs_file configfile normal linux fdt gzio chain echo test regexp smbios sleep reboot halt" \
    "boot/grub/grub.cfg=/root/embedded.cfg"
