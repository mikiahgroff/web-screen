#!/bin/bash
# Turns an x86 PC running Debian 12 or 13 into a full-screen web page.
# Run as any user:
#   bash -c "$(wget -nv -O- https://raw.githubusercontent.com/mikiahgroff/web-screen/main/install.sh)"
# Run it again to update. Your pages and sign-ins are kept.
set -euo pipefail
repo=mikiahgroff/web-screen

die() { echo "Error: $*" >&2; exit 1; }

main() {
  local url=${1:-} admin=${2:-} tmp dm

  . /etc/os-release
  [ "${ID:-}" = debian ] || die "this needs Debian 12 or 13"
  case "${VERSION_ID:-}" in 12|13) ;; *) die "this needs Debian 12 or 13" ;; esac
  [ "$(dpkg --print-architecture)" = amd64 ] || die "this needs a 64-bit x86 PC"

  # Already set up: keep the saved page unless a new one was given.
  if [ -z "$url" ] && [ -s /etc/screen/url ]; then
    echo "This machine is already set up. Updating it and keeping its pages."
  else
    while [[ ! $url =~ ^https?://[^[:space:]]+$ ]]; do
      [ -z "$url" ] || echo "That needs to start with http:// or https:// and have no spaces."
      read -rp "Web address to show: " url || die "no web address given"
    done
  fi

  tmp=$(mktemp -d)
  # shellcheck disable=SC2064
  trap "rm -rf '$tmp'" EXIT

  # Not root yet: fetch this script again and run it as root.
  if [ "$EUID" -ne 0 ]; then
    wget -nv -O "$tmp/install.sh" "https://raw.githubusercontent.com/$repo/main/install.sh"
    if command -v sudo > /dev/null && id -nG | grep -qw sudo; then
      echo "Enter your password if asked."
      sudo bash "$tmp/install.sh" "$url" "$(id -un)"
    else
      echo "Enter the root password you chose when installing Debian."
      su - root -c "$(printf '%q ' bash "$tmp/install.sh" "$url" "$(id -un)")"
    fi
    return
  fi

  # The account you'll use over SSH.
  [ -n "$admin" ] || admin=${SUDO_USER:-}
  if [ -z "$admin" ] || [ "$admin" = root ]; then admin=$(id -nu 1000 2> /dev/null || true); fi
  id "${admin:-?}" > /dev/null 2>&1 || die "couldn't find a normal user account on this machine"

  # Download everything before replacing any files, so a failed download
  # leaves the machine working as it was.
  echo "Installing. This takes a few minutes."
  wget -nv -O "$tmp/src.tar.gz" "https://github.com/$repo/archive/refs/heads/main.tar.gz"
  mkdir "$tmp/src"
  tar -xzf "$tmp/src.tar.gz" -C "$tmp/src" --strip-components=1
  cd "$tmp/src"
  if [ -f /etc/apt/sources.list ]; then sed -i 's/^deb cdrom:/# &/' /etc/apt/sources.list; fi
  apt-get update
  DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    sway swaybg chromium grim jq curl wget ca-certificates sudo openssh-server procps \
    dbus libpam-systemd libgl1-mesa-dri fonts-dejavu-core fonts-noto-color-emoji

  id kiosk > /dev/null 2>&1 || useradd --system --create-home --home-dir /var/lib/kiosk --shell /usr/sbin/nologin kiosk
  usermod -aG video,render,input kiosk
  groupadd -f kiosk-admin
  usermod -aG kiosk-admin "$admin"

  visudo -cf system/screen.sudoers > /dev/null
  install -m 755 bin/* /usr/local/bin/
  install -m 644 system/screen.service /etc/systemd/system/screen.service
  install -m 644 system/screen.pam /etc/pam.d/screen
  install -m 440 system/screen.sudoers /etc/sudoers.d/screen
  install -D -m 644 system/sway.conf /usr/local/share/web-screen/sway.conf
  install -d -m 755 /etc/screen
  if [ -n "$url" ]; then printf '%s\n' "$url" > /etc/screen/url; fi
  chown root:kiosk /etc/screen/url
  chmod 640 /etc/screen/url

  # If Debian was installed with a desktop, stop it from starting at boot.
  # It isn't closed now, because this may be running in one of its windows.
  dm=/etc/systemd/system/display-manager.service
  if [ -L "$dm" ]; then
    name=$(basename "$(readlink -f "$dm")")
    rm -f "$dm"
    if [ "$name" != null ]; then systemctl mask "$name"; fi
  fi

  systemctl daemon-reload
  systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target
  systemctl set-default graphical.target
  systemctl enable screen ssh

  echo
  echo "Done. This machine will show: $(cat /etc/screen/url)"
  echo "To change it later, connect from your computer with:"
  echo "  ssh $admin@$(hostname -I | awk '{print $1}')"
  echo "Restarting in 15 seconds. Press Ctrl+C to restart later."
  sleep 15
  systemctl reboot
}

# Everything is in main, so a cut-off download runs nothing.
main "$@"
