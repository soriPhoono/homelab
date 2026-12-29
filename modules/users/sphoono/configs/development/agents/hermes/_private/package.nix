{ inputs, pkgs }:
let
  # hermes-agent's pm-packages.nix unconditionally adds patchelf #672, but
  # nixpkgs now ships patchelf 0.19.3 which already contains that fix. The
  # patch is detected as reversed, so make its overrideAttrs a no-op.
  patchelfAlreadyFixed = pkgs.patchelf // {
    overrideAttrs = _old: pkgs.patchelf;
  };

  pmPackages = pkgs.callPackage "${inputs.hermes-agent}/nix/pm-packages.nix" {
    patchelf = patchelfAlreadyFixed;
  };
in
inputs.hermes-agent.packages.${pkgs.stdenv.hostPlatform.system}.default.override {
  inherit pmPackages;
}
