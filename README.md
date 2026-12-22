# n4r77 setup v3.3.0

Un setup Sway minimal și rapid: Nix aduce pachetele, iar configurile sunt fișiere simple. Sway și swaylock (fără variantele cu efecte), swaybar + i3status-rust și un workflow de programare cu Helix + tmux. Paleta de culori este Gruvbox dark hard.

## Structură

```
flake.nix         homeConfigurations.n4r77 (pachete, fonturi, servicii de bază)
home.nix          pachetele utilizatorului și serviciile home-manager (mpd, syncthing)
install.sh        pachete de sistem, Nix, /etc, servicii, legare configuri
bin/              scripturi bash independente (verificate cu shellcheck)
config/
  sway/           configurația sway (input, keybinds, reguli, culori, bară, gaps)
  i3status-rust/  config-top.toml (blocurile din bara swaybar)
  foot/           foot.ini (terminal, culori, osc52)
  fuzzel/         fuzzel.ini (launcher aplicații)
  mako/           config (daemon notificări)
  swaylock/       config (ecran de blocare)
  swayosd/        style.css (notificări de volum/luminozitate)
  swayidle/       config (gestiune idle/suspend/lock)
  gammastep/      config.ini (temperatură culoare zi/noapte)
  tmux/           tmux.conf (prefix, layout, aspect)
  helix/          config.toml și themes/dotfiles.toml
  starship.toml   prompt shell pe două rânduri cu glife inline
  btop/           btop.conf și themes/dotfiles.theme
  gtk-3.0/, 4.0/  settings.ini + gtk.css (tema adw-gtk3-dark, accent verde, iconițe Papirus-Dark, cursor Bibata)
  xdg-desktop-portal/ sway-portals.conf
  bash/           dotfiles.sh (aliasuri, funcția sleep, variabile sesiune)
system/
  sway-session    pornește sway cu mediul Nix și ~/.local/bin în PATH
etc/
  greetd/         config.toml (tuigreet)
wallpapers/       wallpaper.png
```

## Instalare

```sh
git clone <repo> ~/linux_dotfiles && cd ~/linux_dotfiles
# userul e setat în flake.nix (user.name / user.home)
./install.sh                    # Fedora sau Debian/Ubuntu, detectată din /etc/os-release
DISTRO=debian ./install.sh      # forțează distribuția
```

Opțiuni: `--only system` (doar pachete și fișiere sistem), `--only user` (pachete Nix și legare configuri) sau `--only configs` (doar actualizare symlink-uri pentru configuri și scripturi).

Ce face, în ordine:

1. **Pachete din sistem**, doar cele care lipsesc: git, curl, xz, sway,
   swaylock, greetd, tuigreet, pipewire, wireplumber, iwd, bluez,
   power-profiles-daemon, upower, lxqt-policykit, portals (wlr, gtk), xdg-utils,
   firefox (`firefox-esr` pe Debian), podman, distrobox.
   Ce nu se poate instala e listat la final (pe Ubuntu instalează `firefox` manual).
2. **Nix**, dacă lipsește (installer-ul oficial, single-user).
3. **Fișiere de sistem și servicii**: `/etc/greetd/config.toml`,
   `/usr/local/bin/sway-session` (backup `*.orig`), iwd (ca backend pentru
   NetworkManager, dacă există), bluetooth, power-profiles-daemon, greetd ca
   display manager.
4. **Pachetele din Nix**: `home-manager switch --flake .#n4r77` și driverele
   GPU pentru aplicațiile din Nix (`non-nixos-gpu-setup`).
5. **Legarea configurilor**: se creează symlink-uri din `config/` către `~/.config/`,
   din `bin/` către `~/.local/bin/`, iar wallpaper-ul este linkat în `~/.config/wallpaper.png`.
   Configurile existente (de ex. un `btop.conf` generat de btop) se salvează ca `*.backup` (dacă există deja unul, ca `*.backup.<dată>`).
   Baza de date Timewarrior (`~/Sync/timewarrior/`) o creează `timer` la prima rulare.

După modificări în fișierele de configurare din `config/sway/`:
- Pentru Sway: `Super+Shift+r` (reload instantaneu, fișierele fiind symlink-uri live).
- Pentru alte aplicații (foot, tmux etc.): reîncărcare proprie sau restart aplicație.
- Pentru adăugare/eliminare de pachete în Nix: `home-manager switch --flake .#n4r77`.

## Aspect

- Ferestre: bordura activă verde (`#689d6a`), cele inactive gri (`#665c54`); latura unde se deschide următoarea fereastră (direcția split-ului) e lime (`#b8bb26`); direcția se alege automat, ca în Hyprland: fereastra nouă se deschide pe latura lungă a celei focalizate (`bin/autosplit`); `Super+e` o inversează manual până la următoarea schimbare de focus.
- Spațiere: 8 px între ferestre și 7 px față de marginea ecranului, inclusiv când este o singură fereastră. În sway `gaps outer` se adună cu `inner`, de aceea în config e `gaps outer -1` (8 + -1 = 7).
- Bara (swaybar + i3status-rust): sus, fundal `#1d2021`, workspaces afișate ca numere (1 … 10). În dreapta: timerul (doar când rulează), modul nu deranja (doar când e activ), modul avion (doar când e activ), layout-ul tastaturii (US/RO), bateria (blocul `battery` din i3status-rust prin UPower: verde > 59%, lime 30–59%, galben 15–29%, roșu < 15%), ora & data.
- Terminal: un singur `foot --server` pornit de sway; `footclient` (Super+Enter, popup-uri, scratchpad, muzică, `ts`) deschide ferestre instant. Dacă serverul cade, `Super+Shift+r` îl repornește.
- Lock (swaylock): wallpaper-ul ca fundal (`~/.config/wallpaper.png`), inel mare în centru.

## Schimbarea temei

Există o singură temă configurată implicit (**Gruvbox dark hard**), iar paleta de culori este scrisă direct în fișierele de configurare. Dacă dorești să o personalizezi, culorile sunt definite în:

- `config/sway/config` (borduri ferestre, culori swaybar)
- `config/i3status-rust/config-top.toml` (iconițe colorate Pango în bară)
- `config/foot/foot.ini` (culorile terminalului și transparența)
- `config/fuzzel/fuzzel.ini` (paleta meniului de lansare)
- `config/mako/config` (notificări)
- `config/swaylock/config` (culorile inelului de deblocare)
- `config/swayosd/style.css` (bara de progres OSD)
- `config/tmux/tmux.conf` (bara de status și bordurile panourilor)
- `config/helix/themes/dotfiles.toml` (tema editorului)
- `config/starship.toml` (promptul shell)
- `config/btop/themes/dotfiles.theme` (monitorul de sistem)
- `config/gtk-3.0/gtk.css` și `config/gtk-4.0/gtk.css` (culoarea de accent GTK)
- `etc/greetd/config.toml` (tema tuigreet)
- `bin/battery-bar` (culorile treptelor bateriei)

## Taste

| Tastă | Acțiune |
|---|---|
| `Super+Enter` | terminal (footclient) |
| `Super+q` | închide fereastra |
| `Super+d` | launcher (fuzzel) |
| `Super+b` | browser (Firefox) |
| `Super+c` | control center (Wi-Fi, Bluetooth, Audio, Profil energie, Night light, Nu deranja, Mod avion cu stare curentă, Timer) |
| `Super+p` | meniu power |
| `Super+m` | playerul de muzică (rmpc pe workspace 10) |
| `Super+t` | time tracking |
| `Super+Shift+p` | proiect: sesiune tmux cu Helix (vezi „Workflow de programare”) |
| `Super+Escape` | lock (swaylock) |
| `Super+Shift+r` | reload sway (singurul reload necesar după modificarea configurilor) |
| `Super+Shift+e` | logout (cu confirmare swaynag) |
| `Super+Space` | US ⇄ RO |
| `Super+e` | inversează direcția următorului split (altfel e automată) |
| `Super+f` | fullscreen |
| `Super+v` | floating toggle |
| `Super+Tab` | focus tiling ⇄ floating |
| `Super+r` | mod resize (hjkl, Enter/Esc iese) |
| `Super+h/j/k/l` | focus stânga / jos / sus / dreapta; cu `Shift` mută fereastra |
| `Super+1…9, 0` | workspace 1..10 (tasta 0 = workspace 10; a doua apăsare revine la workspace-ul anterior) |
| ``Super+` `` | terminal ascuns (scratchpad) |
| `Super+-` / `Super+Shift+-` | arată scratchpad / mută în scratchpad |
| `Super+w` / `Super+Shift+b` / `Super+a` | popup direct Wi-Fi / Bluetooth / Audio |
| `Print`, `Shift+Print`, `Ctrl+Print` | captură ecran / zonă / fereastră |
| `Super+s` | captură zonă cu adnotare GUI popup (satty) |

Volum, luminozitate, media și modul avion (`XF86RFKill`) merg și pe lock screen prin tastele dedicate.
Gest pe touchpad: swipe orizontal cu 3 degete schimbă workspace-ul (`bindgesture` în `config/sway/config`).

Modul avion (`bin/airplane-mode`, intrare și în meniul de control) blochează Wi-Fi și Bluetooth prin rfkill. Starea e citită din rfkill, deci bara, meniul și tasta fizică arată mereu același lucru.

## Aliasuri

| Alias | Acțiune |
|---|---|
| `wifi` / `bt` / `audio` | impala / bluetui / wiremix |
| `sysmon` | btop |
| `ts [dir]` | sesiunea tmux a unui proiect (fără argument: alegi din fzf) |
| `track [proiect]` | pornește timerul (implicit: numele repo-ului git curent) |
| `untrack` / `retrack` | oprește / reia timerul |
| `off`, `reboot`, `sleep`, `logout`, `lock` | acțiuni de sesiune (`sleep 5` rămâne comanda obișnuită) |

## Prompt

Starship, pe două rânduri, cu săgeată îndoită; `❯` devine roșu după o comandă eșuată:

```
╭─  user 󰌢 laptop  󰉋 ~/linux_dotfiles   main 󰔛 3s
╰─❯
```

Se configurează în `config/starship.toml`.

## Workflow de programare: Helix + tmux

O sesiune tmux per proiect, în stilul „tmux-sessionizer”:

| Fereastră | Nume | Rulează | Unde |
|---|---|---|---|
| 1 | `code` | `hx .` | host |
| 2 | `term` | shell | container (`distrobox enter dev`) |

Orice fereastră nouă (`Ctrl-a c`) intră automat în container. Sesiunea
supraviețuiește închiderii terminalului: `Super+Shift+p` pe același proiect o
redeschide exact cum ai lăsat-o.

Proiectele sunt subdirectoarele din `~/code` (implicit); containerul se numește `dev` (implicit).
Se pot ajusta prin variabilele de mediu `TS_PROJECTS` și `TS_CONTAINER` (sau direct în `bin/ts`).

### Pregătire (o singură dată)

```sh
mkdir -p ~/code
distrobox create -n dev -i <imagine>     # ex. registry.fedoraproject.org/fedora-toolbox
distrobox enter dev                       # instalează toolchain-ul și LSP-urile
distrobox-export --bin /usr/bin/rust-analyzer   # din container, pentru fiecare LSP
hx --health rust                          # verificare, de pe host
```

Helix rulează pe host, deci LSP-urile trebuie să fie accesibile de pe host:
exportate din container cu `distrobox-export --bin …` (recomandat) sau instalate
și pe host. distrobox montează `$HOME`, deci proiectul are aceeași cale în ambele.

### Taste tmux

| Tastă | Acțiune |
|---|---|
| `Super+Shift+p` | alegi proiectul din fzf; se deschide Helix pe tot ecranul |
| `Ctrl-a Tab` | comuți între `code` și `term` |
| `Ctrl-a 1` / `Ctrl-a 2` | direct la fereastra 1 / 2 |
| `Ctrl-a c` | fereastră nouă (în container) |
| `Ctrl-a f` | alt proiect, fără să ieși din tmux (popup cu fzf) |
| `Ctrl-a s` | lista sesiunilor |
| `Ctrl-a d` | detach (sesiunea rămâne vie) |
| `Ctrl-a "` / `Ctrl-a %` | split sus-jos / stânga-dreapta, în directorul curent |
| `Ctrl-a r` | reîncarcă configul tmux |
| `Ctrl-a Ctrl-a` | trimite `Ctrl-a` aplicației |

### Taste Helix

| Tastă | Acțiune |
|---|---|
| `gn` / `gp` | tabul (bufferul) următor / anterior |
| `Space b` | lista de buffere |
| `Space f` | file picker |
| `:bc` | închide bufferul curent |
| `Ctrl-w v` | split vertical |
| `Space R` | reîncarcă toate fișierele (după ce un agent extern le-a modificat) |

`lazygit` e instalat, pentru commit-uri din fereastra `term` sau dintr-una separată.

## Time tracking

`timer` (peste timewarrior): proiectele sunt tag-uri. La lock timerul se
oprește; la deblocare apare o notificare cu „Reia” (sau `retrack` din terminal).
Baza de date e în `~/Sync/timewarrior` (variabila `TIMEWARRIORDB` e setată în `bin/timer`, ca să meargă și din bară, lock și meniuri); leagă folderul `~/Sync` între laptopuri
din syncthing (http://127.0.0.1:8384).

## Idle

| Timp | Acțiune |
|---|---|
| 4:50 | ecranul se estompează, ca avertizare (`brightnessctl`) |
| 5:00 | lock (`session lock`) |
| 8:00 | ecranul se stinge (`output * power off`) |
| 15:00 | suspend, doar pe baterie (`idle-suspend`) |

## Per laptop

Setările specifice hardware-ului se editează direct în fișierele simple de config:
- Scalarea display-ului: `config/sway/config` (linia `output eDP-1 scale 1.0`). Ecranele externe conectate sunt activate automat de sway.
- Spațierea ferestrelor: `config/sway/config` (`gaps inner 8`, `gaps outer -1`; vezi explicația de la „Aspect”).
- Night light: orele și temperaturile de culoare în `config/gammastep/config.ini`.

## Wallpaper

Imaginea implicită este `wallpapers/wallpaper.png`, linkată la instalare în `~/.config/wallpaper.png`.
Este folosită de `sway` și `swaylock`. Pentru a schimba wallpaper-ul sau pentru a rula fără wallpaper, editează linia `output * bg ...` din `config/sway/config` și calea din `lock()` din `bin/session` (swaylock primește imaginea prin `-i`). Fișierul nu mai este dependent de git store.

## Baterie

- Bara: `battery-bar` rulează permanent (bloc custom cu `persistent = true`) și scrie la 5 s iconița colorată (verde ≥ 60%, lime 30–59%, galben 15–29%, roșu < 15%) și procentul, citind sysfs fără procese noi.
- Notificări: tot `battery-bar`, câte una la 15% și la 5% pe descărcare.
- Nivel critic: îl gestionează UPower (`CriticalPowerAction` în `/etc/UPower/UPower.conf`, implicit la câteva procente).
- Click pe baterie: `battery-status` (stare și timp estimat).

## Pornirea sesiunii

Sway rulează liniile `exec` în paralel, așa că pornirea stă în `bin/session-start`, în ordine:
mediul ajunge întâi la D-Bus/systemd (portalurile au nevoie de `WAYLAND_DISPLAY`; altfel
aplicațiile GTK pot aștepta zeci de secunde la deschidere), apoi tema GTK, apoi daemonii
(mako, polkit, swayosd, gammastep, swayidle, autosplit).

## Changelog

- **v3.3.0**:
  - Împărțire automată ca în Hyprland (`bin/autosplit`, bash + jq pe evenimentele sway).
  - Idle: lock la 5:00, ecran negru la 8:00 (avertizare estompată la 4:50).
  - Bateria: iconița colorată revine, printr-un singur proces permanent care face și notificările (`battery-watch` șters).
  - `bin/session-start`: pornire ordonată, ca aplicațiile GUI să nu aștepte după portaluri.
  - `airplane-mode`: citește rfkill fără procese noi (meniul de control apare mai repede).
  - `install.sh`: găsește `non-nixos-gpu-setup` și în profilul home-manager din `~/.local/state`, și avertizează dacă lipsește.

- **v3.2.0** (simplitate și viteză):
  - `foot --server` + `footclient`: terminalele și popup-urile se deschid instant.
  - Control center: profilul de energie se citește/schimbă prin `busctl` (nu prin `powerprofilesctl`, care e Python); lista de scurtături e generată din configul sway.
  - Bara nu mai rulează comenzi la 1–2 secunde: nu deranja și modul avion se actualizează pe semnal, timerul pe semnal (îl trimite chiar `timer`) și o dată pe minut; bateria e blocul nativ UPower (`battery-bar` șters).
  - `popup`, `scratch-term`, `music`: fără `jq`, folosesc codul de ieșire al `swaymsg`.
  - `install.sh`: doar Fedora și Debian/Ubuntu, distribuția detectată automat, fără cod de migrare vechi (de la 394 la ~280 de linii).
  - Scurtături duplicate scoase (`Super+Print`, `Super+Shift+s`); `workspace_auto_back_and_forth` pornit; reguli X11 de floating scoase.
  - mako: maxim 3 notificări vizibile, grupate pe aplicație. Helix și tmux: setări redundante scoase.

- **v3.1.0**:
  - Meniul power repornit: opțiunea `exit-on-keyboard-focus-loss=no` din `fuzzel.ini` avea numele greșit (`no-exit-...` e doar flag de linie de comandă), iar `timer` nu găsea baza timewarrior în sesiunea sway și rămânea blocat, deci și `session lock/suspend` rămâneau blocate.
  - `session` și `power-menu` simplificate: lock cu `swaylock -f`, erorile apar ca notificare.
  - `airplane-mode` rescris pe starea rfkill (de la ~240 la ~80 de linii), fără fișier de stare.
  - Fără workspace-uri cu bilute (`1:1`), fără `kanshi`, fără `python3`/`swaybg` în Nix, fără `dconf.settings` (tema GTK se aplică la login din sway), fără `bin/bluetooth-status`.
  - `gaps outer -1` și `swayosd --top-margin 0.5` restaurate; reguli duplicate din sway scoase.
  - `btop.conf` minimal (tema `dotfiles`, nu mai e rescris de btop).
  - `install.sh`: legare pe fișiere (fără legături imbricate), pachete lipsă (`swayidle`, `swaybg`, `upower`, `gsettings`), home-manager din `flake.lock`.

- **v3.0.0**:
  - Migrarea configurațiilor din module Nix în fișiere statice sub `config/`.
  - Eliminarea dependenței de Stylix și a opțiunilor `dotfiles.*`.
  - Migrarea scripturilor din `home/scripts/*.sh` în `bin/` ca executabile de sine stătătoare conforme cu `shellcheck`.
  - Simplificarea `flake.nix` și reducerea `home/` la un singur `home.nix` curat pentru pachete.
  - Eliminarea `system/default.nix` și generării statice din Nix; fișierele de sistem sunt gestionate direct în `system/` și `etc/`.
  - Scoaterea temei light și a ramurilor fără wallpaper: se folosește exclusiv Gruvbox dark hard.
