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
      pulsemixer
      # media, luminozitate
      playerctl
      brightnessctl
      rmpc
      # utilitare & instrumente
      jq
      starship
      timewarrior
      wl-clipboard
      cliphist
      udiskie
      grim
      wl-mirror # monitoare externe în oglindă (bin/monitors)
      slurp
      libnotify
      fzf
      lazygit
      helix
      tmux
      i3status-rust
      foot
      fuzzel
      mako
      gammastep
      autotiling-rs
      btop
      # fonturi & teme
      nerd-fonts.jetbrains-mono
      inter # fontul aplicațiilor GTK
      noto-fonts-color-emoji
      papirus-icon-theme
      bibata-cursors
      adw-gtk3
    ];
  };

  programs.home-manager.enable = true;

  # Șterge săptămânal versiunile de pachete mai vechi de 30 de zile.
  nix.gc = {
    automatic = true;
    options = "--delete-older-than 30d";
  };

  # Distribuție non-NixOS: XDG_DATA_DIRS, drivere GPU pentru aplicațiile din Nix etc.
  targets.genericLinux.enable = true;
  fonts.fontconfig.enable = true;
  xdg.enable = true;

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
