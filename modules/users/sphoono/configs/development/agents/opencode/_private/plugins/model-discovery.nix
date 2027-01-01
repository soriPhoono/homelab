{ inputs, pkgs }:
let
  modelDiscovery = pkgs.buildNpmPackage {
    pname = "opencode-models-discovery";
    version = "2.7.0-9router";

    src = inputs.opencode-models-discovery;

    # Fill missing registry URLs and integrity hashes for offline npm builds.
    patches = [ ./model-discovery-lock.patch ];
    npmDepsHash = "sha256-ZQgpe9qTeZiWP6YPn+xtWgC7wHWrIfWbm3B6iIjM4T4=";
    nativeBuildInputs = [ pkgs.bun ];
    npmBuildScript = "compile";

    installPhase = ''
      runHook preInstall
      mkdir -p $out
      cp -r dist $out/
      runHook postInstall
    '';
  };
in
{
  programs.opencode.settings.plugin = [ "file://${modelDiscovery}/dist" ];
}
