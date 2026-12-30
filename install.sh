#!/usr/bin/env bash
# n4r77 setup — instalare pe Debian 13 (trixie).
#
#   ./install.sh            tot: pachete, configuri, fișiere de sistem, servicii
#   ./install.sh --configs  doar leagă configurile și scripturile
#   ./install.sh --files    doar fișierele de sistem (ex. după schimbarea wallpaper-ului)
#
# Se poate rula din nou oricând: instalează doar ce lipsește.
set -euo pipefail

cd "$(dirname "$(readlink -f "$0")")"
REPO_DIR="$(pwd)"

say() { printf '\033[1;32m==>\033[0m %s\n' "$*"; }
die() { printf '\033[1;31m==>\033[0m %s\n' "$*" >&2; exit 1; }

# ------------------------------------------------------------------ pachete

packages=(
  # firmware pentru orice laptop: Wi-Fi, Bluetooth, sunet, placă video, procesor
  firmware-iwlwifi firmware-realtek firmware-mediatek firmware-atheros firmware-brcm80211
  firmware-sof-signed firmware-intel-sound firmware-cirrus firmware-misc-nonfree
  firmware-amd-graphics firmware-intel-graphics amd64-microcode intel-microcode
  # desktop
  sway xwayland swaybg swayidle swaylock gtklock greetd gtkgreet tuigreet foot fuzzel mako-notifier
  gammastep autotiling wl-mirror xdg-desktop-portal-wlr xdg-desktop-portal-gtk mate-polkit
  libglib2.0-bin gsettings-desktop-schemas libnotify-bin
  # sunet (pipewire-audio aduce și Bluetooth) și muzică
  pipewire-audio pipewire-alsa rtkit alsa-ucm-conf
  pulsemixer playerctl brightnessctl mpd mpdris2 ncmpcpp
  # rețea, energie, stick-uri, imprimante
  iwd bluez upower power-profiles-daemon udisks2 udiskie
  cups system-config-printer cups-pk-helper avahi-daemon libnss-mdns printer-driver-all
  # terminal
  git curl xz-utils jq hx tmux fzf lazygit btop starship timewarrior grim slurp
  wl-clipboard cliphist syncthing podman distrobox
  # aplicații, fonturi, teme
  firefox-esr imv mpv xdg-utils papirus-icon-theme bibata-cursor-theme
  fonts-inter fonts-noto-color-emoji
)

# Cele câteva programe care nu sunt în Debian. Ca să actualizezi unul, schimbă versiunea
# și suma sha256 (o afișează eroarea), apoi rulează din nou scriptul.
yazi=26.9.1 yazi_sum=77d9d41441eaa8f17a555ccd3961ea128321dceac5fc06cf53db131aa60fde8a
impala=0.9.0 impala_sum=8dd39cec5137277717821c48d04cfd49d95b1393c8ff342bd77e538d87684acd
bluetui=0.8.3 bluetui_sum=45df073c86b6e09fe5cb605532aa05e05632ff820ab48489001c5e758ec021a4
i3status=0.34.0 i3status_sum=6787174f749f15e9e177a7730f6abeae05de2b156922f6d02e512b31f35d1d17 # versiunile mai noi cer un Rust mai nou decât cel din Debian 13
nerdfont=3.4.0 nerdfont_sum=ef552a3e638f25125c6ad4c51176a6adcdce295ab1d2ffacf0db060caf8c1582

# fetch <url> <sha256> <fișier>
fetch() {
  curl -fsSL --retry 3 -o "$3" "$1" || die "nu am putut descărca $1"
  echo "$2  $3" | sha256sum --check --quiet || die "suma nu corespunde: $1 are $(sha256sum "$3" | cut -d' ' -f1)"
}

# has <program> <versiune>
has() { "$1" --version 2>/dev/null | grep -wF "$2" >/dev/null; }

install_packages() {
  say "Pachete din Debian"
  sudo apt-get update
  sudo apt-get install -y "${packages[@]}"
}

install_extras() {
  say "Programe care nu sunt în Debian"
  local bin="$HOME/.local/bin" data="$HOME/.local/share" gh=https://github.com
  export PATH="$bin:$PATH"
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  mkdir -p "$bin" "$data/fonts"

  if ! has yazi "$yazi"; then
    echo "  yazi $yazi"
    fetch "$gh/sxyazi/yazi/releases/download/v$yazi/yazi-x86_64-unknown-linux-musl.deb" "$yazi_sum" "$tmp/yazi.deb"
    chmod 755 "$tmp" # apt citește fișierul cu alt user
    sudo apt-get install -y "$tmp/yazi.deb"
  fi
  if ! has impala "$impala"; then
    echo "  impala $impala"
    fetch "$gh/pythops/impala/releases/download/v$impala/impala-x86_64-unknown-linux-musl" "$impala_sum" "$tmp/impala"
    install -m755 "$tmp/impala" "$bin/impala"
  fi
  if ! has bluetui "$bluetui"; then
    echo "  bluetui $bluetui"
    fetch "$gh/pythops/bluetui/releases/download/v$bluetui/bluetui-x86_64-linux-musl" "$bluetui_sum" "$tmp/bluetui"
    install -m755 "$tmp/bluetui" "$bin/bluetui"
  fi
  if ! has i3status-rs "$i3status"; then
    echo "  i3status-rust $i3status (se compilează, durează câteva minute)"
    fetch "$gh/greshake/i3status-rust/archive/refs/tags/v$i3status.tar.gz" "$i3status_sum" "$tmp/i3.tar.gz"
    sudo apt-get install -y --no-install-recommends cargo pkg-config libssl-dev libsensors-dev
    mkdir "$tmp/i3"
    tar -xzf "$tmp/i3.tar.gz" -C "$tmp/i3" --strip-components=1
    (cd "$tmp/i3" && CARGO_HOME="$tmp/cargo" cargo install --quiet --path . --locked --no-default-features --root "$HOME/.local")
    mkdir -p "$data/i3status-rust"
    cp -R "$tmp/i3/files/." "$data/i3status-rust/"
  fi
  if [ ! -e "$data/fonts/JetBrainsMonoNerdFont-Regular.ttf" ]; then
    echo "  JetBrainsMono Nerd Font $nerdfont"
    fetch "$gh/ryanoasis/nerd-fonts/releases/download/v$nerdfont/JetBrainsMono.tar.xz" "$nerdfont_sum" "$tmp/font.tar.xz"
    tar -xJf "$tmp/font.tar.xz" -C "$data/fonts" JetBrainsMonoNerdFont-{Regular,Bold,Italic,BoldItalic}.ttf
    fc-cache "$data/fonts"
  fi
}

# ------------------------------------------------------------------ configuri

# Un .backup deja existent (de obicei originalul) nu se suprascrie.
backup() {
  local to="$1.backup"
  if [ -e "$to" ]; then to="$to-$(date +%Y%m%d-%H%M%S)"; fi
  mv "$1" "$to"
}

# link <fișier din repo> <destinație>: un fișier real deja existent se salvează ca .backup
link() {
  mkdir -p "$(dirname "$2")"
  if [ -e "$2" ] && [ ! -L "$2" ]; then backup "$2"; fi
  ln -sfn "$1" "$2"
}

link_configs() {
  say "Legare configuri (symlink-uri către $REPO_DIR)"
  local file
  mkdir -p "$HOME/.config" "$HOME/.local/bin" "$HOME/.local/share"

  # Legăturile către fișiere care nu mai există în repo
  find "$HOME/.config" "$HOME/.local/bin" "$HOME/.local/share/"{applications,dbus-1} -maxdepth 4 \
    -type l -xtype l -lname "$REPO_DIR/*" -delete 2>/dev/null || true

  for file in bin/*; do link "$REPO_DIR/$file" "$HOME/.local/$file"; done
  while IFS= read -r -d '' file; do
    link "$REPO_DIR/$file" "$HOME/.local/$file"
  done < <(find share -type f -print0)
  while IFS= read -r -d '' file; do
    link "$REPO_DIR/$file" "$HOME/.$file"
  done < <(find config -path config/bash -prune -o ! -type d -print0)
  link "$REPO_DIR/wallpapers/wallpaper.png" "$HOME/.config/wallpaper.png"

  if ! grep -qF "$REPO_DIR/config/bash/dotfiles.sh" "$HOME/.bashrc" 2>/dev/null; then
    printf '\n# n4r77 dotfiles\n. "%s"\n' "$REPO_DIR/config/bash/dotfiles.sh" >>"$HOME/.bashrc"
  fi

  mkdir -p "$HOME/Music" "$HOME/.local/share/mpd/playlists"

  # nici mako, nici systemd nu își recitesc singure configul
  makoctl reload 2>/dev/null || true
  systemctl --user daemon-reload 2>/dev/null || true
}

# ------------------------------------------------------------------ sistem

install_system_files() {
  say "Fișiere de sistem (login, UPower)"
  local file
  sudo install -m755 system/sway-session system/greeter /usr/local/bin/

  # originalele se păstrează o singură dată, ca *.orig
  for file in /etc/greetd/config.toml /etc/UPower/UPower.conf; do
    [ -e "$file.orig" ] || sudo cp -a "$file" "$file.orig"
  done
  sudo install -m644 etc/greetd/* wallpapers/wallpaper.png /etc/greetd/

  # La 6% UPower așteaptă 20 s, apoi oprește laptopul (renunță dacă pui încărcătorul).
  sudo sed -i -E \
    -e 's/^UsePercentageForPolicy=.*/UsePercentageForPolicy=true/' \
    -e 's/^PercentageLow=.*/PercentageLow=29/' \
    -e 's/^PercentageCritical=.*/PercentageCritical=14/' \
    -e 's/^PercentageAction=.*/PercentageAction=6/' \
    -e 's/^CriticalPowerAction=.*/CriticalPowerAction=PowerOff/' /etc/UPower/UPower.conf
}

configure_services() {
  say "Servicii"
  # Rețea: iwd pentru Wi-Fi (prin impala), systemd-networkd pentru cablu. Se aplică la repornire.
  # systemd-resolved se instalează abia aici: poate opri DNS-ul până la repornire.
  sudo install -Dm644 etc/iwd/main.conf /etc/iwd/main.conf
  sudo install -Dm644 etc/systemd/network/20-wired.network /etc/systemd/network/20-wired.network
  sudo install -Dm644 etc/systemd/resolved.conf.d/avahi.conf /etc/systemd/resolved.conf.d/avahi.conf
  sudo apt-get install -y systemd-resolved
  # Instalerul Debian lasă rețeaua în /etc/network/interfaces, unde s-ar bate cu cele două.
  if grep -qE '^\s*iface\s+' <(grep -vE '^\s*iface\s+lo\s' /etc/network/interfaces 2>/dev/null); then
    [ -e /etc/network/interfaces.orig ] || sudo cp -a /etc/network/interfaces /etc/network/interfaces.orig
    printf 'auto lo\niface lo inet loopback\n' | sudo tee /etc/network/interfaces >/dev/null
  fi
  sudo systemctl disable wpa_supplicant 2>/dev/null || true

  # mpd rulează ca user, nu ca serviciu de sistem
  sudo systemctl disable mpd.service mpd.socket
  sudo systemctl --global enable pipewire.socket pipewire-pulse.socket wireplumber.service \
    mpd.service mpDris2.service syncthing.service
  sudo systemctl --global disable foot-server.service foot-server.socket # nefolosit; strică ordinea de pornire
  sudo systemctl enable systemd-networkd systemd-resolved iwd bluetooth cups.socket avahi-daemon power-profiles-daemon

  # cups găsește singur imprimantele din rețea; cups-browsed, după o repornire, le trimite
  # o calitate de tipărire greșită și lucrările se anulează
  sudo systemctl disable cups-browsed

  # altfel pornirea așteaptă până la 2 minute după cablu
  sudo systemctl disable systemd-networkd-wait-online

  # greetd devine ecranul de login
  sudo systemctl enable --force greetd
  sudo systemctl set-default graphical.target
}

# ------------------------------------------------------------------

case "${1:-}" in
  "") ;;
  --configs) link_configs; say "Gata. Sway: Super+Shift+r"; exit ;;
  --files) install_system_files; exit ;;
  *) sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'; exit 1 ;;
esac

[ "$(id -u)" -ne 0 ] || die "rulează scriptul ca user obișnuit, nu ca root"
grep -q '^VERSION_CODENAME=trixie' /etc/os-release || die "scriptul e făcut pentru Debian 13 (trixie)"
sudo -v || die "userul nu are drept de sudo: ca root, rulează «adduser $USER sudo», apoi reloghează-te"

install_packages
install_extras
link_configs
install_system_files
configure_services
say "Gata. Repornește, apoi reconectează Wi-Fi-ul din Super+c."
