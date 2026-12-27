#!/usr/bin/env bash
# n4r77 setup — instalare.
#
#   ./install.sh [--distro fedora|debian] [--only system|files|user|configs] [--configs]
#
# Fără --distro (exceptând --only files, user și configs), scriptul întreabă
# distribuția (cea detectată e sugestia implicită).
#
#   1. utilitarele de sistem care nu vin din Nix (sway, swaylock, greetd,
#      pipewire, git, …), doar dacă lipsesc
#   2. Nix, dacă lipsește
#   3. fișiere de sistem: greetd, sway-session, pragurile UPower
#   4. pachetele din Nix (home-manager switch)
#   5. legarea configurilor (symlink-uri)
#   6. serviciile (la final, pentru că trecerea pe iwd poate întrerupe Wi-Fi-ul)
#
# Cu --only files se rulează doar pasul 3 (ex. după schimbarea wallpaper-ului).
# Cu --only configs (sau --configs) se rulează doar pasul 5 (actualizare symlink-uri).
set -euo pipefail

cd "$(dirname "$(readlink -f "$0")")"
REPO_DIR="$(pwd)"

distro=""
only=""

usage() {
  sed -n '2,18p' "$0" | sed 's/^# \{0,1\}//'
  exit 1
}

while [ $# -gt 0 ]; do
  case "$1" in
    --distro)
      [ $# -ge 2 ] || usage
      distro="$2"
      shift 2
      ;;
    --only)
      [ $# -ge 2 ] || usage
      only="$2"
      shift 2
      ;;
    --configs)
      only="configs"
      shift
      ;;
    -h | --help) usage ;;
    *) usage ;;
  esac
done

say() { printf '\033[1;32m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m==>\033[0m %s\n' "$*" >&2; }

detect_distro() {
  local id="" like=""
  if [ -r /etc/os-release ]; then
    # shellcheck disable=SC1091
    id=$(. /etc/os-release && echo "${ID:-}")
    # shellcheck disable=SC1091
    like=$(. /etc/os-release && echo "${ID_LIKE:-}")
  fi
  case " $id $like " in
    *" fedora "*) echo fedora ;;
    *" debian "* | *" ubuntu "*) echo debian ;;
    *) echo "" ;;
  esac
}

choose() {
  local prompt="$1" default="$2"
  shift 2
  local options=("$@") answer
  echo "$prompt" >&2
  local i=1
  for o in "${options[@]}"; do
    if [ "$o" = "$default" ]; then echo "  $i) $o (implicit)" >&2; else echo "  $i) $o" >&2; fi
    i=$((i + 1))
  done
  read -rp "> " answer
  if [ -z "$answer" ] && [ -n "$default" ]; then
    echo "$default"
  elif [[ "$answer" =~ ^[0-9]+$ ]] && [ "$answer" -ge 1 ] && [ "$answer" -le ${#options[@]} ]; then
    echo "${options[$((answer - 1))]}"
  else
    echo "$answer"
  fi
}

case "$only" in "" | system | files | user | configs) ;; *) usage ;; esac

if [ -z "$only" ] || [ "$only" = system ]; then
  [ -n "$distro" ] || distro=$(choose "Distribuția:" "$(detect_distro)" fedora debian)
  case "$distro" in fedora | debian) ;; *) warn "distribuție necunoscută: $distro"; usage ;; esac
fi

# ------------------------------------------------------------------ pachete

# Pachetele din managerul distribuției. Fiecare intrare: nume pe fedora|debian;
# „a/b” = încearcă a, apoi b; „-” = nu e nevoie pe distribuția respectivă.
packages=(
  "git|git"
  "curl|curl"
  "xz|xz-utils"
  "sway|sway"
  "gtklock|gtklock"
  "swaylock|swaylock"
  "swayidle|swayidle"
  "swaybg|swaybg"
  "greetd|greetd"
  "gtkgreet|gtkgreet"
  "tuigreet|tuigreet"
  "jetbrains-mono-fonts|fonts-jetbrains-mono"
  # audio; pe Debian, pipewire-audio aduce și Bluetooth, ALSA și înlocuiește pulseaudio
  "pipewire|pipewire-audio"
  "wireplumber|wireplumber"
  "pipewire-pulseaudio|pipewire-pulse"
  "pipewire-alsa|pipewire-alsa"
  "alsa-ucm|alsa-ucm-conf"
  "alsa-sof-firmware|firmware-sof-signed" # placa de sunet a multor laptopuri Intel
  "rtkit|rtkit"
  "iwd|iwd"
  "bluez|bluez"
  "tuned-ppd/power-profiles-daemon|power-profiles-daemon"
  "upower|upower"
  "udisks2|udisks2"
  "glib2|libglib2.0-bin"
  "gsettings-desktop-schemas|gsettings-desktop-schemas"
  "lxqt-policykit|lxqt-policykit"
  "-|rfkill"
  "xdg-desktop-portal-wlr|xdg-desktop-portal-wlr"
  "xdg-desktop-portal-gtk|xdg-desktop-portal-gtk"
  "firefox|firefox-esr/firefox"
  "cups|cups"
  "system-config-printer|system-config-printer"
  "cups-pk-helper|cups-pk-helper"
  "avahi|avahi-daemon"
  "nss-mdns|libnss-mdns"
  "podman|podman"
  "distrobox|distrobox"
)

field() {
  local line="$1" n="$2"
  cut -d'|' -f"$n" <<<"$line"
}

distro_index() {
  case "$distro" in fedora) echo 1 ;; debian) echo 2 ;; esac
}

pkg_installed() {
  case "$distro" in
    fedora) rpm -q "$1" >/dev/null 2>&1 ;;
    debian) dpkg-query -W -f='${Status}' "$1" 2>/dev/null | grep "install ok installed" >/dev/null ;;
  esac
}

pkg_install() {
  case "$distro" in
    fedora) sudo dnf install -y "$@" ;;
    debian) sudo apt-get install -y "$@" ;;
  esac
}

pkg_refresh() {
  case "$distro" in
    debian) sudo apt-get update ;;
    fedora) : ;;
  esac
}

missing_pkgs=()

any_installed() {
  local alt
  for alt in ${1//\// }; do pkg_installed "$alt" && return 0; done
  return 1
}

install_alternatives() {
  local alt
  for alt in ${1//\// }; do pkg_install "$alt" && return 0; done
  return 1
}

install_packages() {
  local idx line name
  idx=$(distro_index)
  say "Pachete din sistem ($distro)"
  local todo=()
  for line in "${packages[@]}"; do
    name=$(field "$line" "$idx")
    [ "$name" = "-" ] && continue
    any_installed "$name" || todo+=("$name")
  done
  if [ ${#todo[@]} -eq 0 ]; then
    echo "  toate sunt deja instalate"
    return
  fi
  echo "  de instalat: ${todo[*]}"
  pkg_refresh
  # întâi toate odată (prima variantă din fiecare); dacă eșuează, pe rând,
  # cu alternativele, ca să vedem exact ce lipsește
  local first=()
  for name in "${todo[@]}"; do first+=("${name%%/*}"); done
  if ! pkg_install "${first[@]}"; then
    for name in "${todo[@]}"; do
      any_installed "$name" || install_alternatives "$name" || missing_pkgs+=("$name")
    done
  fi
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
  say "Fișiere de sistem (greetd, greeter, sway-session, UPower)"
  sudo install -Dm755 system/sway-session /usr/local/bin/sway-session
  sudo install -Dm755 system/greeter /usr/local/bin/greeter
  echo "  /usr/local/bin/sway-session, /usr/local/bin/greeter"

  if [ -e /etc/greetd/config.toml ] && [ ! -e /etc/greetd/config.toml.orig ]; then
    sudo cp -a /etc/greetd/config.toml /etc/greetd/config.toml.orig
  fi
  sudo install -Dm644 etc/greetd/config.toml /etc/greetd/config.toml
  sudo sed -i "s/@GREETER_USER@/$(greeter_user)/" /etc/greetd/config.toml
  sudo install -m644 etc/greetd/sway.conf etc/greetd/gtkgreet.css wallpapers/wallpaper.png /etc/greetd/
  echo "  /etc/greetd: config.toml, sway.conf, gtkgreet.css, wallpaper.png"

  # La 6% UPower așteaptă 20 s, apoi oprește laptopul (renunță dacă pui încărcătorul).
  # Edităm fișierul principal: UPower.conf.d e citit abia de la versiunea 1.91.
  local conf=/etc/UPower/UPower.conf
  if [ -f "$conf" ]; then
    [ -e "$conf.orig" ] || sudo cp -a "$conf" "$conf.orig"
    sudo sed -i -E \
      -e 's/^UsePercentageForPolicy=.*/UsePercentageForPolicy=true/' \
      -e 's/^PercentageLow=.*/PercentageLow=29/' \
      -e 's/^PercentageCritical=.*/PercentageCritical=14/' \
      -e 's/^PercentageAction=.*/PercentageAction=6/' \
      -e 's/^CriticalPowerAction=.*/CriticalPowerAction=PowerOff/' "$conf"
    echo "  $conf"
  else
    warn "$conf lipsește; oprirea la baterie critică rămâne pe valorile implicite"
  fi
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

  # Sunetul pornește la login, pentru orice user.
  sudo systemctl --global enable pipewire.socket pipewire-pulse.socket wireplumber.service ||
    warn "serviciile audio nu au putut fi activate"

  sudo systemctl enable --now bluetooth || warn "bluetooth nu a putut fi pornit"
  # Imprimante: cups pornește abia când e nevoie de el; avahi le găsește în rețea.
  sudo systemctl enable --now cups.socket || warn "cups nu a putut fi pornit"
  sudo systemctl enable --now avahi-daemon || warn "avahi nu a putut fi pornit"
  local ppd=power-profiles-daemon
  if [ "$distro" = fedora ] && pkg_installed tuned-ppd; then ppd=tuned-ppd; fi
  sudo systemctl enable --now "$ppd" || warn "$ppd nu a putut fi pornit"
  sudo systemctl restart upower || warn "upower nu a putut fi repornit"

  # greetd devine display manager-ul (înlocuiește gdm/sddm/lightdm).
  sudo systemctl enable --force greetd
  sudo systemctl set-default graphical.target
}

# ------------------------------------------------------------------ home-manager & configuri

switch_home() {
  say "Pachete din Nix (.#n4r77)"
  nix_cmd run ".#default" -- switch --flake ".#n4r77"

  # Aplicațiile din Nix care folosesc OpenGL/Vulkan au nevoie de driverele GPU
  # expuse în /run/opengl-driver pe distribuții non-NixOS.
  local setup
  setup=$(readlink -f "$HOME/.nix-profile/bin/non-nixos-gpu-setup" 2>/dev/null || true)
  if [ -n "$setup" ] && [ -x "$setup" ]; then
    say "Drivere GPU pentru aplicațiile din Nix"
    sudo "$setup"
  fi
}

# Un .backup deja existent (de obicei originalul) nu se suprascrie.
backup() {
  local to="$1.backup"
  if [ -e "$to" ]; then to="$to-$(date +%Y%m%d-%H%M%S)"; fi
  mv "$1" "$to"
}

link_configs() {
  say "Legare configuri (symlink-uri live către $REPO_DIR)"
  mkdir -p "$HOME/.config" "$HOME/.local/bin"

  # Scripturi în ~/.local/bin
  for script in "$REPO_DIR"/bin/*; do
    [ -f "$script" ] || continue
    ln -sf "$script" "$HOME/.local/bin/$(basename "$script")"
  done

  # Curăță symlink-urile vechi/rupte din ~/.local/bin care țintesc acest repo
  for link in "$HOME/.local/bin"/*; do
    [ -L "$link" ] || continue
    if [ ! -e "$link" ]; then
      case "$(readlink "$link" 2>/dev/null || true)" in
        "$REPO_DIR"/bin/*) rm -f "$link" ;;
      esac
    fi
  done

  # Instalările vechi au legat directoare întregi (ex. ~/.config/sway sau
  # ~/.config/btop/themes) către repo. Le scoatem: altfel `ln -sf` de mai jos ar
  # scrie prin ele, chiar peste fișierele din repo.
  find "$HOME/.config" -maxdepth 3 -type l -xtype d -lname "$REPO_DIR/config/*" -delete 2>/dev/null || true

  # Legăturile către configuri care nu mai există în repo
  find "$HOME/.config" -maxdepth 4 -type l -xtype l -lname "$REPO_DIR/config/*" -delete 2>/dev/null || true

  # Fiecare fișier din config/ (în afară de bash/) devine symlink în ~/.config,
  # păstrând structura de directoare. Un fișier real deja existent se salvează ca .backup.
  local file rel dest
  while IFS= read -r -d '' file; do
    rel="${file#"$REPO_DIR"/config/}"
    dest="$HOME/.config/$rel"
    mkdir -p "$(dirname "$dest")"
    if [ -e "$dest" ] && [ ! -L "$dest" ]; then backup "$dest"; fi
    ln -sfn "$file" "$dest"
  done < <(find "$REPO_DIR/config" -path "$REPO_DIR/config/bash" -prune -o ! -type d -print0)

  # Wallpaper
  ln -sfn "$REPO_DIR/wallpapers/wallpaper.png" "$HOME/.config/wallpaper.png"

  # nici mako, nici systemd nu își recitesc singure configul
  makoctl reload 2>/dev/null || true
  systemctl --user daemon-reload 2>/dev/null || true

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
    echo "  Sway: Super+Shift+r. Programele pornite la login (mako, swayidle etc.) cer relogare."
    return
  fi
  say "Gata: n4r77${distro:+ ($distro)}"
  if [ ${#missing_pkgs[@]} -gt 0 ]; then
    warn "Nu s-au putut instala din $distro: ${missing_pkgs[*]}"
    warn "Instalează-le manual, apoi rulează din nou scriptul."
  fi
  echo
  echo "  Containerul de dev (o singură dată):  distrobox create -n dev -i <imagine>"
  echo "  Apoi repornește sau deloghează-te ca să intri prin greetd."
}

# ------------------------------------------------------------------

if [ "$only" = configs ]; then
  link_configs
  summary
  exit 0
fi

if [ "$only" = files ]; then
  install_system_files
  say "Gata: fișiere de sistem actualizate"
  exit 0
fi

if [ "$only" != user ]; then
  install_packages
  install_nix
  install_system_files
else
  install_nix
fi
if [ "$only" != system ]; then
  switch_home
  link_configs
fi
if [ "$only" != user ]; then configure_services; fi
summary
