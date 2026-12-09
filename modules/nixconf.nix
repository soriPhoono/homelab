{ inputs, lib, ... }:
let
  # The caches the flake's own parts declare (flake.nix nixConfig, generated
  # from flake-system/_meta). Declared on the daemon too, so every client
  # uses them, including untrusted ones such as the Hermes sandbox proxy,
  # which may not add substituters of its own.
  flakeCaches = (import ../flake.nix).nixConfig;
in
{
  den = {
    default = {
      nixos = { config, ... }: {
        nix =
          let
            flakeInputs = lib.filterAttrs (_: lib.isType "flake") inputs;
          in
          {
            settings = {
              # download-buffer-size = 1073741824;

              # Enable flakes and new 'nix' command
              experimental-features = [
                "nix-command"
                "flakes"
              ];
              # Opinionated: disable global registry
              flake-registry = "";

              trusted-users = config.users.groups.wheel.members;

              # Limit the number of cores used per build job to prevent OOM
              # during memory-intensive compilations (like browsers).
              max-jobs = 1;
              cores = 4;

              # Common substituters applicable to all systems
              substituters = [
                "https://cache.nixos.org"
                "https://nix-community.cachix.org"
              ];
              trusted-public-keys = [
                "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
                "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
              ];
              inherit (flakeCaches) extra-substituters;
              inherit (flakeCaches) extra-trusted-public-keys;
            };
            # Opinionated: disable channels
            channel.enable = false;

            # Opinionated: make flake registry and nix path match flake inputs
            registry = lib.mapAttrs (_: flake: { inherit flake; }) flakeInputs;
            nixPath = lib.mapAttrsToList (n: _: "${n}=flake:${n}") flakeInputs;
          };
        programs.nix-ld.enable = true;
      };
      homeManager = { pkgs, ... }: {
        nix =
          let
            flakeInputs = lib.filterAttrs (_: lib.isType "flake") inputs;
          in
          {
            # HM needs a package to generate nix.conf; hosts inherit theirs.
            package = lib.mkDefault pkgs.nix;
            settings = {
              # download-buffer-size = 1073741824;

              # Enable flakes and new 'nix' command
              experimental-features = [
                "nix-command"
                "flakes"
              ];
              # Opinionated: disable global registry
              flake-registry = "";

              # Limit the number of cores used per build job to prevent OOM
              # during memory-intensive compilations (like browsers).
              max-jobs = 1;
              cores = 4;

              # Common substituters applicable to all systems
              substituters = [
                "https://cache.nixos.org"
                "https://nix-community.cachix.org"
              ];
              trusted-public-keys = [
                "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
                "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
              ];
            };

            # Opinionated: make flake registry and nix path match flake inputs
            registry = lib.mapAttrs (_: flake: { inherit flake; }) flakeInputs;
            nixPath = lib.mapAttrsToList (n: _: "${n}=flake:${n}") flakeInputs;
          };
      };
    };
  };
}
