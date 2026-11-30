{
  description = "n4r77 setup v3.0.0: sway, swaylock, swaybar + i3status-rust, workflow de dev cu helix + tmux";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      # Schimbă aici dacă userul diferă pe laptopuri.
      user = {
        name = "andrew";
        home = "/home/andrew";
      };

      n4r77 = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = {
          inherit user;
        };
        modules = [
          ./home.nix
          { home.backupFileExtension = "backup"; }
        ];
      };
    in
    {
      homeConfigurations = { inherit n4r77; };

      formatter.${system} = pkgs.nixfmt;
    };
}
