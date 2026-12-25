{
  conf,
  nixpkgs,
  nixpkgs-stable,
  home-manager,
  sops-nix,
  impermanence,
  ...
}@inputs:
let
  inherit (conf) system;
  inherit (nixpkgs) lib;

  pkgs = import nixpkgs {
    inherit system;
    config.allowUnfreePredicate =
      pkg:
      builtins.elem (lib.getName pkg) [
        "discord"
        "discord-unwrapped"
        "spotify"
        "obsidian"
        "steam"
        "steam-unwrapped"
        "nvidia-x11"
        "nvidia-settings"
        "nvidia-kernel-modules"
        "xow_dongle-firmware"
        "xone-dongle-firmware"
        "firefox-esr-140-bin-unwrapped"
        "firefox-esr-140-bin-unwrapped-140.17.0esr"
      ];
    config.permittedInsecurePackages = [
      "firefox-esr-140-bin-unwrapped-140.17.0esr"
    ];
  };

  pkgs-stable = import nixpkgs-stable {
    inherit system;
  };

  scripts = import ../scripts.nix { inherit pkgs; }; # i need to think of a better way for this mess

  specialArgs = {
    inherit scripts pkgs-stable;
  }
  // inputs;
in
nixpkgs.lib.nixosSystem {
  inherit system pkgs specialArgs;

  modules = [
    home-manager.nixosModules.home-manager
    {
      home-manager.extraSpecialArgs = {
        inherit conf scripts pkgs-stable;
      };
      home-manager.useGlobalPkgs = true;
      home-manager.useUserPackages = true;
      home-manager.sharedModules = [ sops-nix.homeManagerModules.sops ];
    }
    sops-nix.nixosModules.sops
    impermanence.nixosModules.impermanence

    conf.hostConfig
    conf.hardware-configuration

    ./boot.nix
    ./cups.nix
    ./font.nix
    ./general.nix
    ./keyring.nix
    ./layout.nix
    ./networking.nix
    ./nix.nix
    ./pam.nix
    ./pipewire.nix
    ./sops.nix
    ./ssh.nix
    ./steam.nix
    ./users.nix
    ./virtualisation.nix
    (if conf.window-system == "x11" then ./x11 else ./wayland)
  ]
  ++ conf.host-modules;
}
