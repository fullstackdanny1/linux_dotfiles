{
  config,
  pkgs,
  user,
  ...
}:
{
  home = {
    username = user.name;
    homeDirectory = user.home;
    stateVersion = "26.05";

    packages = with pkgs; [
      # rețea, bluetooth, audio
      impala
      bluetui
      wiremix
      pulsemixer
      # media, luminozitate
      playerctl
      brightnessctl
      rmpc
      # utilitare & instrumente
      swaybg
      jq
      python3
      starship
      timewarrior
      wl-clipboard
      grim
      slurp
      satty
      libnotify
      fzf
      lazygit
      helix
      tmux
      i3status-rust
      foot
      fuzzel
      mako
      swayosd
      gammastep
      kanshi
      btop
      # fonturi & teme
      nerd-fonts.jetbrains-mono
      noto-fonts-color-emoji
      papirus-icon-theme
      bibata-cursors
      adw-gtk3
    ];
  };

  programs.home-manager.enable = true;

  # Distribuție non-NixOS: XDG_DATA_DIRS, drivere GPU pentru aplicațiile din Nix etc.
  targets.genericLinux.enable = true;
  fonts.fontconfig.enable = true;
  xdg.enable = true;

  # Preferințe GTK / portal (dconf) pentru aplicații GTK 3, GTK 4 / libadwaita și xdg-desktop-portal-gtk
  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      gtk-theme = "adw-gtk3-dark";
      icon-theme = "Papirus-Dark";
      cursor-theme = "Bibata-Modern-Classic";
      cursor-size = 24;
      font-name = "JetBrainsMono Nerd Font 11";
    };
  };

  # ---------------------------------------------------------------- muzică
  services.mpd = {
    enable = true;
    musicDirectory = "${config.home.homeDirectory}/Music";
    extraConfig = ''
      audio_output {
        type "pipewire"
        name "PipeWire"
      }
    '';
  };
  services.mpd-mpris.enable = true; # tastele media / playerctl / bara

  # ---------------------------------------------------------------- sincronizare
  services.syncthing.enable = true;
}
