# n4r77 setup

Un setup Sway minimal și rapid: Nix aduce pachetele, iar configurile sunt fișiere simple. Sway și gtklock (fără variantele cu efecte), swaybar + i3status-rust și un workflow de programare cu Helix + tmux. Paleta de culori este Gruvbox dark hard.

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
  gtklock/        config.ini și style.css (ecran de blocare cu ceas)
  swaylock/       config (rezerva, dacă gtklock nu pornește)
  swayidle/       config (gestiune idle/suspend/lock)
  gammastep/      config.ini (temperatură culoare zi/noapte)
  tmux/           tmux.conf (prefix, layout, aspect)
  helix/          config.toml și themes/dotfiles.toml
  starship.toml   prompt shell pe două rânduri cu glife inline
  mimeapps.list   aplicațiile implicite
  systemd/user/   sway-session.target și serviciile de fundal (mako, swayidle, gammastep …)
  btop/           btop.conf și themes/dotfiles.theme
  gtk-3.0/        (gtk-4.0 e symlink) settings.ini + gtk.css (tema adw-gtk3-dark, accent verde, iconițe Papirus-Dark, cursor Bibata)
  xdg-desktop-portal/ sway-portals.conf
  bash/           dotfiles.sh (aliasuri, variabile sesiune)
system/
  greeter         ecranul de login: gtkgreet, cu tuigreet ca rezervă
  sway-session    pornește sway cu mediul Nix și ~/.local/bin în PATH
etc/
  greetd/         config.toml, sway.conf și gtkgreet.css (ecranul de login)
wallpapers/       wallpaper.png
```

## Instalare

```sh
git clone <repo> ~/linux_dotfiles && cd ~/linux_dotfiles
# userul e setat în flake.nix (user.name / user.home)
./install.sh                    # întreabă distribuția (o sugerează pe cea detectată)
./install.sh --distro fedora    # sau direct
```

Opțiuni: `--distro fedora|debian`, `--only system` (pachete, Nix, fișiere de sistem și servicii), `--only files` (doar fișierele de sistem: greetd, greeter, sway-session, UPower), `--only user` (pachete Nix și legare configuri) sau `--only configs` / `--configs` (doar actualizare symlink-uri pentru configuri și scripturi).

Ce face, în ordine:

1. **Pachete din sistem**, doar cele care lipsesc: git, curl, xz, sway,
   gtklock, swaylock, greetd, gtkgreet, tuigreet, pipewire și wireplumber (sunet, inclusiv Bluetooth), iwd, bluez,
   power-profiles-daemon (tuned-ppd pe Fedora), lxqt-policykit, portals (wlr, gtk),
   udisks2, cups (imprimante), avahi, firefox, podman, distrobox.
   Ce nu se poate instala e listat la final.
2. **Nix**, dacă lipsește (installer-ul oficial, single-user).
3. **Fișiere de sistem**: `/etc/greetd/`, `/usr/local/bin/sway-session`, `/usr/local/bin/greeter`
   și pragurile de baterie din `/etc/UPower/UPower.conf` (backup `*.orig`).
4. **Pachetele din Nix**: `home-manager switch --flake .#n4r77` și driverele
   GPU pentru aplicațiile din Nix (`non-nixos-gpu-setup`).
5. **Legarea configurilor**: se creează symlink-uri din `config/` către `~/.config/`,
   din `bin/` către `~/.local/bin/`, iar wallpaper-ul este linkat în `~/.config/wallpaper.png`.
   Configurile existente (de ex. un `btop.conf` generat de btop) se salvează ca `*.backup` (cu dată în nume, dacă există deja unul).
   Baza de date Timewarrior (`~/Sync/timewarrior/`) o creează `timer` la prima rulare.
6. **Servicii**: iwd (ca backend pentru NetworkManager, dacă există), bluetooth,
   cups și avahi (imprimante), profilurile de energie, UPower, greetd ca display manager. Sunt la final pentru
   că trecerea pe iwd poate întrerupe Wi-Fi-ul.

După modificări în fișierele de configurare din `config/sway/`:
- Pentru Sway: `Super+Shift+r` (reload instantaneu, fișierele fiind symlink-uri live).
- Pentru alte aplicații (foot, tmux etc.): reîncărcare proprie sau restart aplicație.
- Pentru adăugare/eliminare de pachete în Nix: `home-manager switch --flake .#n4r77`.

## Aspect

- Ferestre: bordura activă verde (`#689d6a`), cele inactive gri (`#665c54`); latura unde se deschide următoarea fereastră (direcția split-ului) e lime (`#b8bb26`); `autotiling-rs` o alege automat (pe latura mai lungă), iar `Super+e` o schimbă manual.
- Spațiere: 6 px între ferestre și 7 px față de marginea ecranului, inclusiv când este o singură fereastră. În sway `gaps outer` se adună cu `inner`, de aceea în config e `gaps outer 1` (6 + 1 = 7); bara e aliniată la aceeași margine.
- Bara (swaybar + i3status-rust): sus, fundal `#1d2021`, workspaces afișate ca numere (1 … 10). În dreapta: timerul (doar când rulează), „ecran mereu aprins” (doar când e activ), modul nu deranja (doar când e activ), modul avion (doar când e activ), Wi-Fi (iconiță după semnal), layout-ul tastaturii (US/RO), bateria (colorată dinamic), ora & data.
- Lock (gtklock): ceas, dată și câmpul de parolă peste wallpaper-ul estompat.
- Volum și luminozitate: bară într-o notificare mako (`bin/osd`).

## Schimbarea temei

Există o singură temă configurată implicit (**Gruvbox dark hard**), iar paleta de culori este scrisă direct în fișierele de configurare. Dacă dorești să o personalizezi, culorile sunt definite în:

- `config/sway/config` (borduri ferestre, culori swaybar)
- `config/i3status-rust/config-top.toml` (iconițele din bară și treptele bateriei)
- `config/foot/foot.ini` (culorile terminalului și transparența)
- `config/fuzzel/fuzzel.ini` (paleta meniului de lansare)
- `config/mako/config` (notificări)
- `config/gtklock/style.css` și `config/swaylock/config` (ecranul de blocare)
- `config/tmux/tmux.conf` (bara de status și bordurile panourilor)
- `config/helix/themes/dotfiles.toml` (tema editorului)
- `config/starship.toml` (promptul shell)
- `config/btop/themes/dotfiles.theme` (monitorul de sistem)
- `config/gtk-3.0/gtk.css`, folosit și de GTK 4 prin symlink (culoarea de accent GTK)
- `etc/greetd/gtkgreet.css` (ecranul de login) și `system/greeter` (tema tuigreet, rezerva)

## Taste

| Tastă | Acțiune |
|---|---|
| `Super+Enter` | terminal (foot) |
| `Super+q` | închide fereastra |
| `Super+d` | launcher (fuzzel) |
| `Super+b` | browser (Firefox) |
| `Super+y` | manager de fișiere (yazi) |
| `Super+c` | control center (vezi „Control center”) |
| `Super+/` | cheatsheet: lista scurtăturilor |
| `Super+p` | meniu power |
| `Super+m` | playerul de muzică (rmpc pe workspace 10) |
| `Super+t` | time tracking: alegi proiectul și pornește timerul; cât rulează, prima opțiune îl oprește |
| `Super+Shift+p` | proiect: sesiune tmux cu Helix (vezi „Workflow de programare”) |
| `Super+Escape` | lock (gtklock) |
| `Super+Shift+r` | reload sway (singurul reload necesar după modificarea configurilor) |
| `Super+Shift+e` | logout (cu confirmare swaynag) |
| `Super+Space` | US ⇄ RO |
| `Super+Ctrl+h/j/k/l` | schimbă locul cu fereastra vecină, fără să strice layout-ul |
| `Super`+drag stânga / dreapta | mută / redimensionează fereastra cu mouse-ul |
| `Super+g` | grup cu taburi ⇄ split |
| `Super+e` | schimbă manual direcția următorului split (`split toggle`) |
| `Super+f` | fullscreen |
| `Super+v` | floating toggle |
| `Super+Tab` | focus tiling ⇄ floating |
| `Super+r` | mod resize (hjkl, Enter/Esc iese) |
| `Super+h/j/k/l` | focus stânga / jos / sus / dreapta; cu `Shift` mută fereastra |
| `Super+1…9, 0` | workspace 1..10 (tasta 0 = workspace 10) |
| ``Super+` `` | terminal ascuns (scratchpad) |
| `Super+-` / `Super+Shift+-` | arată scratchpad / mută în scratchpad |
| `Super+s` / `Super+Shift+s` / `Super+Ctrl+s` | captură zonă / ecran / fereastră (fișier și clipboard) |
| `Super+Shift+v` | istoricul clipboard-ului (ultimele 100, ținut doar în RAM) |
| `Super+n` / `Super+Shift+n` | închide notificarea / o readuce pe ultima închisă |

Volum, luminozitate, media și modul avion (`XF86RFKill`) merg și pe lock screen prin tastele dedicate.
O tastă ținută apăsat rulează comanda o singură dată (`--no-repeat`); doar volumul, media, luminozitatea și redimensionarea (modul resize) se repetă. Dacă un meniu fuzzel e deschis, orice tastă de meniu îl închide.
Gest pe touchpad: swipe orizontal cu 3 degete schimbă workspace-ul (`bindgesture` în `config/sway/config`).

Modul avion (`bin/airplane-mode`, intrare și în meniul de control) blochează Wi-Fi și Bluetooth prin rfkill. Starea e citită din rfkill, deci bara, meniul și tasta fizică arată mereu același lucru.

**Control center** (`bin/control-center`): fiecare rând arată starea curentă.

| Intrare | Ce face |
|---|---|
| Scoate stick USB | demontează și oprește stick-ul, apoi anunță când îl poți scoate (apare doar dacă e montat ceva) |
| Wi-Fi / Bluetooth / Audio | rețeaua, dispozitivul conectat și ieșirea audio; deschide `impala` / `bluetui` / `wiremix` (`d` alege ieșirea implicită) |
| Profil energie | doar profilurile suportate (lipsește pe un PC fără profiluri) |
| Night light | auto, pornit, oprit |
| Ecran mereu aprins | fără estompare, lock și suspend la inactivitate, până îl oprești sau te reloghezi; la închiderea capacului ecranul se blochează ca de obicei |
| Nu deranja, Mod avion | pornit / oprit |
| Monitoare externe | oglindă, al doilea ecran, separat |
| Imprimante | adaugi, alegi implicita și vezi coada de tipărire (`system-config-printer`) |

**Monitoare externe** (`bin/monitors`, din meniul de control): `Oglindă` (toate arată ecranul laptopului, prin wl-mirror), `Al doilea` (toate arată același al doilea workspace), `Separat` (un workspace pe fiecare ecran, implicit). Cu un singur monitor, ultimele două sunt identice.

**Night light**: `auto` (după orele din `config/gammastep/config.ini`, implicit la login), `pornit` (culori calde imediat) sau `oprit`.

**Cheatsheet** (`bin/cheatsheet`): generat din comentariile `#:` din `config/sway/config`.

## Aliasuri

| Alias | Acțiune |
|---|---|
| `wifi` / `bt` / `audio` | impala / bluetui / wiremix |
| `sysmon` | btop |
| `ts [dir]` | sesiunea tmux a unui proiect (fără argument: alegi din fzf) |
| `track [proiect]` | pornește timerul (implicit: numele repo-ului git curent) |
| `untrack` / `retrack` | oprește / reia timerul |
| `off`, `reboot`, `lock` | acțiuni de sesiune |

## Prompt

Starship, pe două rânduri, cu săgeată îndoită; `❯` devine roșu după o comandă eșuată. Userul și hostul apar doar prin SSH:

```
╭─ 󰉋 ~/linux_dotfiles   main 󰔛 3s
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

## Aplicații implicite

Definite în `config/mimeapps.list`: directoare în `yazi`, text în Helix, imagini în `imv`,
video și audio în `mpv`, PDF și link-uri în Firefox. `yazi` și Helix se deschid în foot
(`xdg.desktopEntries` din `home.nix`).

## Servicii de fundal

`mako`, `swayidle`, `gammastep`, `polkit-agent`, `battery-warn`, `clipboard`, `udiskie` și
`autotiling-rs` sunt servicii systemd, pornite la login de `sway-session.target` și repornite
dacă pică. Stare și jurnal: `systemctl --user status swayidle`, `journalctl --user -u swayidle`.

## Time tracking

`timer` (peste timewarrior): proiectele sunt tag-uri. La lock timerul se
oprește; la deblocare apare o notificare cu „Reia” (sau `retrack` din terminal).
Baza de date e în `~/Sync/timewarrior` (variabila `TIMEWARRIORDB` e setată în `bin/timer`, ca să meargă și din bară, lock și meniuri); leagă folderul `~/Sync` între laptopuri
din syncthing (http://127.0.0.1:8384).

## Idle

| Timp | Acțiune |
|---|---|
| 4:30 | ecranul se estompează la 10%, dacă nu e deja mai jos (`brightnessctl`) |
| 5:00 | lock (`session lock`) |
| 5:30 | ecranul se stinge (`output * power off`) |
| 15:00 | suspend, doar pe baterie; pe priză așteaptă până scoți încărcătorul (`idle-suspend`) |

## Stick-uri USB

Se montează automat (`udiskie`) în `/run/media/$USER` sau `/media/$USER`.
Înainte să scoți stick-ul: „Scoate stick USB” din control center (`bin/usb-eject`).

## Baterie

Notificări la 29%, 14% și 6% (`bin/battery-warn`). La 6% UPower oprește laptopul
după 20 de secunde, dacă nu conectezi încărcătorul. Pragurile sunt în `/etc/UPower/UPower.conf`.

## Per laptop

Setările sway doar pentru un laptop se pun în `~/.config/sway/local.d/*.conf`, în afara repo-ului,
și au prioritate față de `config/sway/config`:

```sh
mkdir -p ~/.config/sway/local.d
echo 'output eDP-1 scale 1.5' > ~/.config/sway/local.d/laptop.conf
```

Restul se editează direct în fișierele de config:
- Scalarea implicită a display-ului: `config/sway/config` (linia `output eDP-1 scale 1.0`). Ecranele externe conectate sunt activate automat de sway.
- Spațierea ferestrelor: `config/sway/config` (`gaps inner 6`, `gaps outer 1`; vezi explicația de la „Aspect”).
- Night light: orele și temperaturile de culoare în `config/gammastep/config.ini`.

## Wallpaper

Imaginea implicită este `wallpapers/wallpaper.png`, linkată la instalare în `~/.config/wallpaper.png`.
Are 3840x2160, fundal `#282828` (puțin mai deschis decât bara și terminalele, `#1d2021`) și textul estompat la 45%, ca să se vadă discret prin terminal (`alpha` în `foot.ini`). E folosită de `sway`, de ecranul de blocare și de cel de login. Pentru alt wallpaper, înlocuiește fișierul și rulează `./install.sh --only files` (login-ul are o copie în `/etc/greetd/`).
