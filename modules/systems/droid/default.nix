# nix-on-droid support: Android phones and tablets as den hosts.
#
#   den.hosts.aarch64-linux.<host> = {
#     nixOnDroid.enable = true;
#     users.<user> = { };
#   };
#
# builds `nixOnDroidConfigurations.<host>`, applied on the device with
#
#   nix-on-droid switch --flake github:soriPhoono/homelab#<host>
#
# Host aspects configure the device through the `nixOnDroid` class, and the
# user's `homeManager` content lands in nix-on-droid's single-user
# `home-manager.config`. den's own home-manager battery only serves
# nixos/darwin hosts, so this file registers a second home environment for
# the same `homeManager` class, scoped to `nixOnDroid` hosts.
#
# nix-on-droid has exactly one user. Declare one user per host.
{
  den,
  inputs,
  lib,
  ...
}:
let
  class = "nixOnDroid";

  homeEnv = den.lib.home-env.makeHomeEnv {
    className = "homeManager";
    ctxName = "nod-hm";
    supportedOses = [ class ];
    optionPath = "nod-home-manager";
    # nix-on-droid ships its own home-manager integration; nothing to import.
    getModule = _: { };
    forwardPathFn = _: [
      "home-manager"
      "config"
    ];
  };

  # Options den's generic batteries set on every host class. nix-on-droid
  # has no equivalent, so they are accepted and ignored.
  denCompat = {
    options = {
      networking.hostName = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Set by den.batteries.hostname. Unused on nix-on-droid.";
      };
      # den routes the `user` class here for every host and user.
      users.users = lib.mkOption {
        type = lib.types.attrsOf lib.types.deferredModule;
        default = { };
        description = "Set by den's user class. nix-on-droid has a single, fixed user.";
      };
      nixpkgs.hostPlatform = lib.mkOption {
        type = lib.types.raw;
        default = null;
        description = "Set by den for every host. nix-on-droid takes the platform from pkgs.";
      };
    };
  };

  # Home Manager under nix-on-droid: no systemd, and a home directory fixed
  # by the Android app.
  homeCompat =
    {
      config,
      lib,
      ...
    }:
    let
      ageKey = "${config.xdg.configHome}/sops/age/keys.txt";
      sopsService = config.systemd.user.services.sops-nix.Service;
    in
    {
      # den.batteries.define-user assumes /home/<user>.
      home.homeDirectory = lib.mkForce "/data/data/com.termux.nix/files/home";

      # The NixOS hosts read the user's age key from /run/secrets, which
      # does not exist here. Copy the key to this path once, by hand.
      sops.age.keyFile = lib.mkForce ageKey;
      home.sessionVariables.SOPS_AGE_KEY_FILE = lib.mkForce ageKey;
      # %r expands to $XDG_RUNTIME_DIR, which Android does not set. App data
      # is private to the nix-on-droid app.
      sops.defaultSymlinkPath = "${config.xdg.dataHome}/sops-nix/secrets";
      sops.defaultSecretsMountPoint = "${config.xdg.dataHome}/sops-nix/secrets.d";
      # sops-nix decrypts from a systemd user service; run it on activation.
      home.activation.sops-nix = lib.mkForce (
        lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          run env ${toString sopsService.Environment} ${toString sopsService.ExecStart}
        ''
      );
    };

  hostConf =
    { config, ... }:
    {
      options.nixOnDroid.enable = lib.mkEnableOption "building this host with nix-on-droid";

      config = lib.mkIf config.nixOnDroid.enable {
        inherit class;
        intoAttr = [
          "nixOnDroidConfigurations"
          config.name
        ];
        instantiate =
          { modules, ... }:
          inputs.nix-on-droid.lib.nixOnDroidConfiguration {
            pkgs = import inputs.nixpkgs {
              inherit (config) system;
              overlays = [ inputs.nix-on-droid.overlays.default ];
            };
            home-manager-path = inputs.home-manager.outPath;
            modules = modules ++ [ denCompat ];
          };
      };
    };
in
{
  flake-file.inputs.nix-on-droid = {
    url = "github:nix-community/nix-on-droid";
    inputs = {
      nixpkgs.follows = "nixpkgs";
      home-manager.follows = "home-manager";
    };
  };

  den = {
    classes.${class}.description = "nix-on-droid Android environment";

    schema = {
      host = {
        imports = [
          hostConf
          homeEnv.hostConf
        ];
        includes = [
          homeEnv.battery
          (
            { host, ... }:
            lib.optionalAttrs (host.class == class) {
              ${class} = {
                assertions = [
                  {
                    assertion = lib.length (lib.attrNames host.users) == 1;
                    message = "nix-on-droid host ${host.name} must declare exactly one user.";
                  }
                ];
                # The account name is cosmetic on Android; matching it keeps
                # home.username in agreement with den.batteries.define-user.
                user.userName = lib.mkIf (host.users != { }) (lib.head (lib.attrValues host.users)).userName;
                system.stateVersion = lib.mkDefault "24.05";
                nix.extraOptions = ''
                  experimental-features = nix-command flakes
                '';
                home-manager = {
                  backupFileExtension = "hm-backup";
                  sharedModules = [ homeCompat ];
                };
              };
            }
          )
        ];
      };
      user.includes = [ homeEnv.userDetect ];
    };
  };
}
