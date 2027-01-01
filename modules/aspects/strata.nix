{ inputs, den, ... }:
{
  flake-file.inputs.strata-nix = {
    url = "github:MaximRock/strata-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.strata = {
    homeManager =
      { pkgs, ... }:
      let
        # Sphinx 9 in nixpkgs requires Python 3.13, which breaks the upstream
        # Python 3.12 environment through transitive documentation build inputs.
        python312 = pkgs.python313;
      in
      {
        imports = [ inputs.strata-nix.homeModules.default ];

        programs.strata = {
          enable = true;
          package = pkgs.callPackage "${inputs.strata-nix}/strata.nix" { inherit python312; };
        };

        xdg.configFile."strata/run-defaults.json".text = builtins.toJSON {
          idle_unload_s = 900;
        };
      };

    rx7900xtx.qwen4 = {
      includes = [
        den.aspects.strata
      ];

      homeManager = { pkgs, ... }: {
        programs.strata.engines = [
          inputs.strata-nix.packages.${pkgs.stdenv.hostPlatform.system}.strata-q4-lite-hip-rx7900
        ];
      };
    };

    # The Qwen4 SYCL package is Battlemage AOT only and never starts on an
    # integrated Xe-LPG iGPU. Inkling-2-Mini's engine covers intel-arc plus
    # the spir64 JIT fallback, which Meteor Lake can run. The iGPU shares
    # system RAM, so the engine plans it as one UMA pool sized from
    # MemAvailable; a model that does not fit is refused at start.
    intel.inkling = {
      includes = [
        den.aspects.strata
      ];

      homeManager = { pkgs, ... }: {
        programs.strata.engines = [
          inputs.strata-nix.packages.${pkgs.stdenv.hostPlatform.system}.strata-inkling-sycl
        ];
      };
    };
  };
}
