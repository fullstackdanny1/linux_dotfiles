{
  config,
  pkgs,
  user,
  ...
}:
let
  # Doar temele folosite. Papirus moștenește „breeze”, care n-are index: GTK îi citea
  # sute de directoare la pornirea fiecărei aplicații. Bibata vine cu 12 variante.
  icons = pkgs.runCommandLocal "icons" { } ''
    mkdir -p $out/share/icons
    cp -r ${pkgs.papirus-icon-theme}/share/icons/Papirus{,-Dark} \
      ${pkgs.bibata-cursors}/share/icons/Bibata-Modern-Classic $out/share/icons
    chmod -R u+w $out
    sed -i 's/^Inherits=.*/Inherits=hicolor/' $out/share/icons/Papirus{,-Dark}/index.theme
  '';
in
{
  home = {
    # și pentru aplicațiile pornite din sway (yazi deschide fișierele text cu $EDITOR)
    sessionVariables = {
      EDITOR = "hx";
      VISUAL = "hx";
    };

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
      wf-recorder # bin/record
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
      # fișiere, imagini, video (aplicațiile implicite: config/mimeapps.list)
      yazi
      imv
      mpv
      xdg-utils
      # fonturi & teme
      nerd-fonts.jetbrains-mono
      inter # fontul aplicațiilor GTK
      noto-fonts-color-emoji
      icons # Papirus și cursorul Bibata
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

  # Aplicații de terminal, deschise explicit în foot: xdg-open și GTK nu știu de foot.
  xdg.desktopEntries = {
    yazi = {
      name = "Yazi";
      genericName = "Manager de fișiere";
      icon = "yazi";
      exec = "foot yazi %f";
      categories = [
        "System"
        "FileManager"
      ];
      mimeType = [ "inode/directory" ];
    };
    Helix = {
      name = "Helix";
      genericName = "Editor de text";
      icon = "helix";
      exec = "foot hx %F";
      categories = [
        "Utility"
        "TextEditor"
      ];
      mimeType = [ "text/plain" ];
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
