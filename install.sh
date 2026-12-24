#!/bin/bash
# For x86 mini PCs running Debian 12 or 13 with no desktop. Installs everything it needs.
# Usage: sudo bash install.sh 'https://example.com/page' [ssh-user]
# Safe to run again.
set -euo pipefail
cd "$(dirname "$0")"

die() { echo "Error: $*" >&2; exit 1; }

[ "$EUID" -eq 0 ] || die "run it with sudo: sudo bash install.sh 'https://example.com/page'"
url=${1:-}
[[ $url =~ ^https?://[^[:space:]]+$ ]] || die "give a web address: sudo bash install.sh 'https://example.com/page'"
. /etc/os-release
[ "${ID:-}" = debian ] || die "this needs Debian 12 or 13"
case "${VERSION_ID:-}" in 12|13) ;; *) die "this needs Debian 12 or 13" ;; esac
[ "$(dpkg --print-architecture)" = amd64 ] || die "this needs a 64-bit x86 PC"
[ ! -e /etc/systemd/system/display-manager.service ] || die "a desktop is installed. Use Debian without one"

# The person who will SSH in: second argument, or whoever ran sudo, or the first normal user.
admin=${2:-${SUDO_USER:-}}
if [ -z "$admin" ] || [ "$admin" = root ]; then admin=$(id -nu 1000 2>/dev/null || true); fi
[ -n "$admin" ] && id "$admin" > /dev/null 2>&1 || die "name the SSH user as the second argument"

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
  cage chromium grim curl ca-certificates sudo openssh-server procps \
  dbus libpam-systemd libgl1-mesa-dri fonts-dejavu-core fonts-noto-color-emoji

id kiosk > /dev/null 2>&1 || useradd --system --create-home --home-dir /var/lib/kiosk --shell /usr/sbin/nologin kiosk
usermod -aG video,render,input kiosk
groupadd -f kiosk-admin
usermod -aG kiosk-admin "$admin"

install -m 755 bin/* /usr/local/bin/
install -m 644 system/screen.service /etc/systemd/system/screen.service
install -m 644 system/screen.pam /etc/pam.d/screen
visudo -cf system/screen.sudoers > /dev/null
install -m 440 system/screen.sudoers /etc/sudoers.d/screen
install -d -m 755 /etc/screen

systemctl daemon-reload
systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target
systemctl set-default graphical.target
systemctl enable screen
/usr/local/bin/set-url "$url"
echo
echo "Done. Now run: sudo reboot"
echo "To change the page later, connect as: $admin@$(hostname -I | awk '{print $1}')"
