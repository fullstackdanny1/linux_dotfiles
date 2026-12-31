# Changelog

- **v4.0.0**: doar Debian 13, fără Nix.
  - Scoase `flake.nix`, `flake.lock`, `home.nix` și suportul pentru Fedora (ultima versiune cu ele: v3.11.0, commit `d6ca0aa`). O instalare veche nu trebuie actualizată la v4: reinstalează cu Debian.
  - `install.sh` rescris: o singură listă de pachete; `yazi`, `impala`, `bluetui` și Nerd Font sunt descărcate separat, cu versiuni fixate.
  - Înlocuite cu variantele din Debian: `wiremix` → `pulsemixer`, `rmpc` → `ncmpcpp`, `autotiling-rs` → `autotiling`, tema `adw-gtk3` → `Adwaita-dark`, `lxqt-policykit` → `mate-polkit`.
  - Rețea fără NetworkManager: întrerupea reconectarea la Wi-Fi făcută de `iwd`. Acum `iwd` (Wi-Fi), `systemd-networkd` (cablu, cu prioritate) și `systemd-resolved` (DNS).
  - `install.sh` instalează și firmware (Wi-Fi, Bluetooth, sunet, video), drivere de imprimantă și Xwayland.
  - `cups-browsed` oprit: după o repornire strica tipărirea. CUPS găsește singur imprimantele din rețea.
  - `mako` nu mai pornește de două ori; greetd folosește tty7.
  - Ferestrele mici (Wi-Fi, audio etc.) rămân deschise dacă programul dă eroare, ca să poți citi mesajul.
  - Meniurile, notificările, scurtăturile și `install.sh` sunt în engleză.
  - Login: direct `tuigreet`, fără `gtkgreet` și sesiunea sway de dinaintea lui; culori Gruvbox și font mai mare în consolă.
  - Bara: Waybar (din Debian) în locul `i3status-rust`, care trebuia compilat. Click pe volum, Bluetooth și rețea; arată și titlul ferestrei, conexiunea prin cablu, volumul, iar data și ora sunt în mijloc. Timpul rămas al bateriei apare la hover (scos `bin/battery-status`).
  - Bara: workspace-ul activ are o linie verde deasupra; rețeaua și Bluetooth (nou) doar ca iconițe, timerul fără numele proiectului (apare la hover).
  - Helix din pachetul oficial: cel din Debian nu are evidențierea codului.
  - Temă Gruvbox pentru `yazi`, cu iconițe simple.
  - `--only files` a devenit `--files`; `--distro` și celelalte variante `--only` nu mai există.

- **v3.11.0**:
  - Control center mai scurt: scoase alegerea separată a ieșirii audio, înregistrarea ecranului și monitorul de sistem (`sysmon` în terminal). Audio arată dispozitivul folosit.
  - Wi-Fi, Bluetooth și Audio se deschid doar din control center (fără `Super+w`, `Super+Shift+b`, `Super+a`); `wiremix` în locul lui `pulsemixer`.
  - Tastele ținute apăsat nu mai repetă comanda (în afară de volum, media, luminozitate și redimensionare); a doua apăsare închide meniul fuzzel deschis.
  - `bin/control-center` rescris mai scurt (de la 126 la 59 de linii); profilul de energie și imprimantele apar doar dacă există. „Nu deranja” se vede doar în bară, fără notificare.
  - Scos modul avion (tasta fizică merge în continuare, prin kernel). Night light e doar pornit (după oră) sau oprit.
  - Imprimante: intrare în control center (`system-config-printer`); `install.sh` instalează cups și avahi.
  - Sunet: `install.sh` instalează și suportul Bluetooth (lipsea pe Debian), ALSA și firmware-ul Intel SOF, și activează serviciile.

- **v3.10.0**:
  - Control center: scoaterea stick-urilor USB, ecran mereu aprins, ieșirea audio, înregistrarea ecranului; Wi-Fi, Bluetooth și Audio își arată starea.
  - Profil energie: apar doar profilurile suportate, iar erorile (și cele de la modul avion) ajung în notificări.
  - Scoase din meniu: time tracking (`Super+t`) și cheatsheet (acum `Super+/`).

- **v3.9.0**:
  - Reparat: un timer blocat nu mai împiedică blocarea ecranului; notificările critice rămân până le închizi; `install.sh` nu mai suprascrie un `.backup` existent și curăță legăturile către configuri șterse.
  - Programele de fundal sunt servicii systemd (`config/systemd/user/`), repornite dacă pică. Night light folosește două servicii în locul căutării de procese.
  - Suspend la idle: pe priză așteaptă și suspendă dacă scoți încărcătorul. Ecranul nu mai devine mai luminos la estompare.
  - Aplicații: `yazi` (`Super+y`), `imv`, `mpv` și aplicații implicite (`config/mimeapps.list`).
  - Setări per laptop în `~/.config/sway/local.d/`; `install.sh --only files`.
  - Istoric bash comun și mai lung; ora din bară se actualizează la 5 s; contrast mai bun în fuzzel.

- **v3.8.6**:
  - Spațiul dintre ferestre: 6 px; padding-ul terminalelor: 16 px.
  - Ecranul de blocare apare imediat (înainte: peste 1 s negru), iar aplicațiile GTK pornesc mai repede: Papirus nu mai aduce tema „breeze”, pe care GTK o citea director cu director la fiecare pornire. Cu un singur cursor Bibata, profilul Nix e cu ~0,6 GB mai mic.
  - Login: fără `daemon-reload` (îl face `install.sh`), iar setările GTK se aplică în fundal.
  - Sway: scoase setările implicite și regulile pentru dialoguri X11.

- **v3.8.5**:
  - Bara: workspace-urile și ora sunt aliniate cu marginile ferestrelor; butoane mai înguste, cifrele inactive mai estompate.
  - Spațiul dintre ferestre: 4 px în loc de 8 (marginea ecranului rămâne 7).

- **v3.8.4**:
  - Două tonuri: bara și terminalele închise (`#1d2021`, terminale 90% opace), wallpaper-ul puțin mai deschis (`#282828`). Workspace-ul curent e doar cu cifra verde.

- **v3.8.3**:
  - Textul din wallpaper e centrat vizual, în spațiul de sub bară.
  - Bara: tot textul în același gri (`#bdae93`), doar ora e deschisă la culoare.

- **v3.8.2**:
  - Ecranul de login: `gtkgreet`, în stilul ecranului de blocare; `tuigreet` rămâne ca rezervă automată.
  - Bara: fundal puțin mai deschis decât ferestrele, workspace-ul curent pe verde, ora accentuată.
  - Dacă `gtklock` nu pornește, o notificare spune de ce s-a folosit `swaylock`.

- **v3.8.1**:
  - Tasta fizică pentru modul avion: o tratează kernelul, scriptul nu o mai inversează încă o dată.
  - `Super+t` poate opri timerul. Bara de volum/luminozitate redesenată, în culoarea chenarului.
  - Iconița Wi-Fi în albastrul paletei (`#83a598`). Erorile `gtklock` ajung în `$XDG_RUNTIME_DIR/gtklock.log`.

- **v3.8.0**:
  - Monitoare externe din meniul de control (`bin/monitors`): oglindă, al doilea ecran sau separat.
  - Night light cu trei moduri: auto, pornit, oprit.
  - `bin/cheatsheet`, generat din comentariile `#:` din configul sway.
  - `popup` înlocuit de `toggle`; `pulsemixer` în locul lui `wiremix`; scoasă funcția `sleep` din bash.

- **v3.7.0**:
  - Wallpaper redesenat la 4K, estompat, pe fundalul terminalului; terminale mai transparente, cu padding de 12 px.
  - Bara: iconiță Wi-Fi; nu deranja și modul avion doar ca iconițe. Prompt fără user și host în afara SSH.
  - Fontul Inter în aplicațiile GTK; notificările aliniate cu ferestrele.

- **v3.6.0**:
  - Ecranul de blocare: ceas și dată peste wallpaper-ul estompat (`gtklock`).
  - Volum și luminozitate prin `mako` (`bin/osd`), fără `swayosd`; `satty` scos. Nimic din setup nu mai folosește GTK 4.
  - Capturi: `Super+s` zonă, cu `Shift` ecran, cu `Ctrl` fereastră.

- **v3.5.0**:
  - Ecran de blocare cu ceas și dată: `gtklock`, cu `swaylock` ca rezervă.
  - Meniul de control se deschide mai repede: profilul de energie se citește direct prin D-Bus, nu cu `powerprofilesctl` (Python, ~100 ms).

- **v3.4.0**:
  - Adăugat: istoric clipboard (`Super+Shift+v`), taste pentru notificări (`Super+n`, `Super+Shift+n`), montare automată USB (`udiskie`), curățare săptămânală Nix.
  - Scos: suportul pentru Arch, tastele `Print` (capturile sunt acum pe `Super+s`, cu `Shift` / `Ctrl` / `Alt`), aliasurile `wifi`, `bt`, `audio`, `sysmon`, `logout`.

- **v3.3.0**:
  - Layout automat cu `autotiling-rs`; `Super+Ctrl+hjkl` schimbă ferestrele între ele, `Super+g` grup cu taburi, `Super`+drag mută/redimensionează.
  - Pornirea sesiunii în `bin/autostart`, în ordine: mediul, `sway-session.target`, apoi aplicațiile (portalurile nu mai întârzie deschiderea aplicațiilor GTK).

- **v3.2.0**:
  - Reparat: `Super+t` deschide alegerea proiectului; Night light își vede corect starea și se poate opri din meniu; proiectele cu spații în nume apar întregi.
  - Bateria: blocul nativ din i3status-rust în locul `battery-bar`; avertizările sunt în `battery-warn`, iar oprirea la 6% o face UPower (nu mai e anulată de un reload sway).
  - Bara: nu deranja, modul avion și timerul se actualizează prin semnal, nu prin interogare la 1-2 secunde.
  - `music` și `scratch-term` unite în `popup`; `pulsemixer` scos (rămâne `wiremix`); cheatsheet-ul se generează din configul sway; gtk-4.0 e symlink la gtk-3.0.
  - `install.sh`: serviciile se configurează la final, `pacman -Syu`, `tuned-ppd` pe Fedora, Firefox inclus, `--only user` nu mai întreabă distribuția.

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
