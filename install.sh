#!/usr/bin/env bash
# n4r77 setup v3.3.0 — instalare pe Fedora sau Debian/Ubuntu.
#
#   ./install.sh [--only system|user|configs]
#
#   1. pachetele de sistem care nu vin din Nix (sway, swaylock, greetd, pipewire, …)
#   2. Nix, dacă lipsește
#   3. /etc/greetd/config.toml, /usr/local/bin/sway-session și serviciile
#   4. pachetele din Nix (home-manager switch)
#   5. symlink-uri pentru config/, bin/ și wallpaper
#
#   --only system: pașii 1-3   --only user: pașii 2, 4, 5   --only configs: pasul 5
#   Distribuția se detectează din /etc/os-release; DISTRO=fedora|debian o forțează.
set -euo pipefail

cd "$(dirname "$(readlink -f "$0")")"
REPO_DIR="$(pwd)"

usage() {
  sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'
  exit "${1:-1}"
}

only=""
case "${1:-}" in
  "") ;;
  --only) only="${2:-}" ;;
  -h | --help) usage 0 ;;
  *) usage ;;
esac
case "$only" in "" | system | user | configs) ;; *) usage ;; esac

say() { printf '\033[1;32m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m==>\033[0m %s\n' "$*" >&2; }

detect_distro() {
  local ids=""
  # shellcheck disable=SC1091
  [ -r /etc/os-release ] && ids=$(. /etc/os-release && echo "${ID:-} ${ID_LIKE:-}")
  case " $ids " in
    *" fedora "*) echo fedora ;;
    *" debian "* | *" ubuntu "*) echo debian ;;
  esac
}

distro="${DISTRO:-}"
if [ "$only" != configs ]; then
  [ -n "$distro" ] || distro=$(detect_distro)
  case "$distro" in
    fedora | debian) ;;
    *) warn "distribuție nesuportată (doar Fedora și Debian/Ubuntu); forțează cu DISTRO=fedora|debian"; exit 1 ;;
  esac
fi

# ------------------------------------------------------------------ pachete

fedora_pkgs=(
  git curl xz sway swaylock swayidle swaybg greetd tuigreet
  pipewire wireplumber pipewire-pulseaudio iwd bluez power-profiles-daemon upower
  glib2 gsettings-desktop-schemas lxqt-policykit
  xdg-desktop-portal-wlr xdg-desktop-portal-gtk xdg-utils firefox podman distrobox
)
debian_pkgs=(
  git curl xz-utils sway swaylock swayidle swaybg greetd tuigreet
  pipewire wireplumber pipewire-pulse iwd bluez power-profiles-daemon upower
  libglib2.0-bin gsettings-desktop-schemas lxqt-policykit rfkill
  xdg-desktop-portal-wlr xdg-desktop-portal-gtk xdg-utils firefox-esr podman distrobox
)

missing_pkgs=()

# shellcheck disable=SC2016  # ${Status} e pentru dpkg-query, nu pentru shell
installed() {
  case "$distro" in
    fedora) rpm -q "$1" >/dev/null 2>&1 ;;
    debian) [ "$(dpkg-query -W -f='${Status}' "$1" 2>/dev/null)" = "install ok installed" ] ;;
  esac
}

pkg_install() {
  case "$distro" in
    fedora) sudo dnf install -y "$@" ;;
    debian) sudo apt-get install -y "$@" ;;
  esac
}

install_packages() {
  say "Pachete din sistem ($distro)"
  local wanted=() todo=() p
  case "$distro" in
    fedora) wanted=("${fedora_pkgs[@]}") ;;
    debian) wanted=("${debian_pkgs[@]}") ;;
  esac
  for p in "${wanted[@]}"; do installed "$p" || todo+=("$p"); done
  if [ ${#todo[@]} -eq 0 ]; then
    echo "  toate sunt deja instalate"
    return
  fi
  echo "  de instalat: ${todo[*]}"
  [ "$distro" = debian ] && sudo apt-get update
  # întâi toate odată; dacă eșuează, pe rând, ca să știm exact ce lipsește
  pkg_install "${todo[@]}" && return
  for p in "${todo[@]}"; do
    installed "$p" || pkg_install "$p" || missing_pkgs+=("$p")
  done
}

# ------------------------------------------------------------------ nix

nix_cmd() { nix --extra-experimental-features 'nix-command flakes' "$@"; }

load_nix() {
  local f
  for f in /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh "$HOME/.nix-profile/etc/profile.d/nix.sh"; do
    # shellcheck disable=SC1090
    if [ -f "$f" ]; then . "$f"; return; fi
  done
}

install_nix() {
  load_nix
  if command -v nix >/dev/null; then
    say "Nix e deja instalat ($(nix --version))"
    return
  fi
  say "Instalez Nix (single-user)"
  sh <(curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install) --no-daemon --yes
  load_nix
  command -v nix >/dev/null || {
    warn "nix nu e în PATH după instalare; deschide un shell nou și rulează din nou"
    exit 1
  }
}

# ------------------------------------------------------------------ fișiere de sistem

greeter_user() {
  for u in greeter greetd _greetd; do
    if id "$u" >/dev/null 2>&1; then
      echo "$u"
      return
    fi
  done
  echo greeter
}

install_system_files() {
  say "Fișiere de sistem (greetd, sway-session)"
  sudo install -Dm755 system/sway-session /usr/local/bin/sway-session
  echo "  /usr/local/bin/sway-session"

  if [ -e /etc/greetd/config.toml ] && [ ! -e /etc/greetd/config.toml.orig ]; then
    sudo cp -a /etc/greetd/config.toml /etc/greetd/config.toml.orig
  fi
  sudo install -Dm644 etc/greetd/config.toml /etc/greetd/config.toml
  sudo sed -i "s/@GREETER_USER@/$(greeter_user)/" /etc/greetd/config.toml
  echo "  /etc/greetd/config.toml"
}

configure_services() {
  say "Servicii"

  # Wi-Fi prin iwd (impala vorbește cu iwd). Dacă există NetworkManager, îl
  # punem să folosească iwd ca backend; altfel iwd își face singur DHCP.
  if systemctl is-enabled --quiet NetworkManager 2>/dev/null; then
    sudo mkdir -p /etc/NetworkManager/conf.d
    printf '[device]\nwifi.backend=iwd\n' | sudo tee /etc/NetworkManager/conf.d/wifi-backend-iwd.conf >/dev/null
    sudo systemctl disable --now wpa_supplicant 2>/dev/null || true
    sudo systemctl enable iwd
    sudo systemctl restart NetworkManager || true
  else
    sudo mkdir -p /etc/iwd
    [ -f /etc/iwd/main.conf ] || printf '[General]\nEnableNetworkConfiguration=true\n' | sudo tee /etc/iwd/main.conf >/dev/null
    sudo systemctl enable --now iwd
  fi

  sudo systemctl enable --now bluetooth || warn "bluetooth nu a putut fi pornit"
  sudo systemctl enable --now power-profiles-daemon || warn "power-profiles-daemon nu a putut fi pornit"

  # greetd devine display manager-ul (înlocuiește gdm/sddm/lightdm).
  sudo systemctl enable --force greetd
  sudo systemctl set-default graphical.target
}

# ------------------------------------------------------------------ home-manager & configuri

switch_home() {
  say "Pachete din Nix (.#n4r77)"
  nix_cmd run ".#default" -- switch --flake ".#n4r77"

  # Aplicațiile din Nix care folosesc OpenGL/Vulkan au nevoie de driverele GPU
  # expuse în /run/opengl-driver pe distribuții non-NixOS. Fără ele pornesc greu,
  # pe randare software. Profilul home-manager poate fi în oricare din cele două locuri.
  local p setup=""
  for p in "$HOME/.nix-profile" "${XDG_STATE_HOME:-$HOME/.local/state}/nix/profiles/home-manager/home-path"; do
    if [ -x "$p/bin/non-nixos-gpu-setup" ]; then setup=$(readlink -f "$p/bin/non-nixos-gpu-setup"); break; fi
  done
  if [ -n "$setup" ]; then
    say "Drivere GPU pentru aplicațiile din Nix"
    sudo "$setup"
  else
    warn "non-nixos-gpu-setup nu a fost găsit; aplicațiile GUI din Nix vor folosi randare software"
  fi
}

link_configs() {
  say "Legare configuri (symlink-uri live către $REPO_DIR)"
  mkdir -p "$HOME/.config" "$HOME/.local/bin"

  # Scripturi în ~/.local/bin
  for script in "$REPO_DIR"/bin/*; do
    [ -f "$script" ] || continue
    ln -sf "$script" "$HOME/.local/bin/$(basename "$script")"
  done

  # Scoate legăturile rupte către scripturi șterse din repo
  for link in "$HOME/.local/bin"/*; do
    [ -L "$link" ] || continue
    if [ ! -e "$link" ]; then
      case "$(readlink "$link" 2>/dev/null || true)" in
        "$REPO_DIR"/bin/*) rm -f "$link" ;;
      esac
    fi
  done

  # Fiecare fișier din config/ (în afară de bash/) devine symlink în ~/.config,
  # păstrând structura de directoare. Un fișier real deja existent se salvează ca .backup.
  local file rel dest
  while IFS= read -r -d '' file; do
    rel="${file#"$REPO_DIR"/config/}"
    dest="$HOME/.config/$rel"
    mkdir -p "$(dirname "$dest")"
    if [ -e "$dest" ] && [ ! -L "$dest" ]; then
      # nu suprascrie un backup mai vechi (inclusiv cele făcute de home-manager)
      if [ -e "$dest.backup" ]; then mv "$dest" "$dest.backup.$(date +%Y%m%d%H%M%S)"; else mv "$dest" "$dest.backup"; fi
    fi
    ln -sfn "$file" "$dest"
  done < <(find "$REPO_DIR/config" -path "$REPO_DIR/config/bash" -prune -o -type f -print0)

  # Wallpaper
  ln -sfn "$REPO_DIR/wallpapers/wallpaper.png" "$HOME/.config/wallpaper.png"

  # Bash integrat
  mkdir -p "$HOME/.bashrc.d"
  ln -sfn "$REPO_DIR/config/bash/dotfiles.sh" "$HOME/.bashrc.d/dotfiles.sh"
  if [ -L "$HOME/.bashrc" ] && [ ! -e "$HOME/.bashrc" ]; then
    rm -f "$HOME/.bashrc"
  fi
  if [ ! -e "$HOME/.bashrc" ]; then
    if [ -f /etc/skel/.bashrc ]; then
      cp /etc/skel/.bashrc "$HOME/.bashrc"
    else
      printf '[ -f /etc/bashrc ] && . /etc/bashrc\n' > "$HOME/.bashrc"
    fi
  fi
  if ! grep -qE 'bashrc\.d(/dotfiles\.sh|/\*)' "$HOME/.bashrc"; then
    printf '\n# n4r77 dotfiles\n[ -f ~/.bashrc.d/dotfiles.sh ] && . ~/.bashrc.d/dotfiles.sh\n' >> "$HOME/.bashrc"
  fi
}

# ------------------------------------------------------------------ rezumat

summary() {
  echo
  if [ "$only" = configs ]; then
    say "Gata: configuri actualizate"
    return
  fi
  say "Gata: n4r77 ($distro)"
  if [ ${#missing_pkgs[@]} -gt 0 ]; then
    warn "Nu s-au putut instala: ${missing_pkgs[*]}"
    warn "Instalează-le manual (pe Ubuntu, firefox în loc de firefox-esr), apoi rulează din nou."
  fi
  echo
  echo "  Containerul de dev (o singură dată):  distrobox create -n dev -i <imagine>"
  echo "  Apoi repornește sau deloghează-te ca să intri prin greetd."
}

# ------------------------------------------------------------------

case "$only" in
  configs) link_configs ;;
  system) install_packages; install_nix; install_system_files; configure_services ;;
  user) install_nix; switch_home; link_configs ;;
  "") install_packages; install_nix; install_system_files; configure_services; switch_home; link_configs ;;
esac
summary
