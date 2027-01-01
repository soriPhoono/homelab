{
  inputs,
  lib,
  pkgs,
}:
{ config, ... }:
{
  imports = [
    ./plugins/honcho.nix
    (import ./plugins/model-discovery.nix { inherit inputs pkgs; })

    ./providers/9router.nix
    ./providers/strata.nix

    (import ./skills.nix { inherit inputs lib pkgs; })
    ./mcp.nix
  ];

  programs.opencode = {
    enable = true;
    package =
      let
        agent = pkgs.opencode;
      in
      pkgs.symlinkJoin {
        inherit (agent) pname version meta;
        name = "${agent.pname}-wrapped-${agent.version}";

        paths = [ agent ];
        buildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          for bin in $out/bin/*; do
            if [ -f "$bin" ] && [ -x "$bin" ]; then
              wrapProgram "$bin" \
                --prefix PATH : ${
                  lib.makeBinPath [
                    pkgs.nodejs
                    pkgs.python3
                  ]
                } \
                --run 'export OPENCODE_DISABLE_CLAUDE_CODE=1' \
                --run '[ ! -r ${
                  lib.escapeShellArg config.sops.secrets."api/honcho-api-key".path
                } ] || export HONCHO_API_KEY="$(< ${
                  lib.escapeShellArg config.sops.secrets."api/honcho-api-key".path
                })"' \
                --run '[ ! -r ${
                  lib.escapeShellArg config.sops.secrets."api/9router-api-key".path
                } ] || export NINEROUTER_API_KEY="$(< ${
                  lib.escapeShellArg config.sops.secrets."api/9router-api-key".path
                })"' \
                --set HONCHO_WORKSPACE software-development \
                --set HONCHO_PEER_NAME ${lib.escapeShellArg config.home.username}
            fi
          done
        '';
      };
    context = ''
      ${builtins.readFile ../../assets/USER.md}

      ${builtins.readFile ../assets/AGENTS.md}
    '';
    agents =
      lib.mapAttrs' (name: _: lib.nameValuePair (lib.removeSuffix ".md" name) (../assets/agents/${name}))
        (
          lib.filterAttrs (name: type: type == "regular" || lib.hasSuffix ".md" name) (
            builtins.readDir ../assets/agents
          )
        );
  };
}
