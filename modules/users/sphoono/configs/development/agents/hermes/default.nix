{
  den,
  inputs,
  lib,
  ...
}:
{
  flake-file.inputs.hermes-agent.url = "github:NousResearch/hermes-agent";

  den.aspects.sphoono.development.agents.hermes = {
    homeManager =
      { config, pkgs, ... }:
      let
        nixSandboxSocket = "${config.xdg.stateHome}/hermes/nix-daemon.sock";
        hermesPackage = import ./_private/package.nix { inherit inputs pkgs; };
      in
      {
        imports = [
          inputs.hermes-agent.homeManagerModules.default
          (import ./_private/mem0.nix { inherit inputs; })
        ];

        programs.hermes-agent.enable = true;
        services.hermes-agent.package = hermesPackage;

        # The bundled google-workspace skill's OAuth setup script runs on the
        # Hermes venv, and needs Google's auth libraries from the `google`
        # extra. Its API calls run in the sandbox through gws, mounted below.
        services.hermes-agent.extraDependencyGroups = [ "google" ];

        sops.secrets."api/9router-api-key" = { };

        # 9router on sphoono-vps, over the tailnet. Hermes discovers the
        # models from /v1/models, so none are listed here; pick the default
        # with `hermes model`. key_cmd reads the sops secret at run time, so
        # the key stays out of the store, ~/.hermes/.env and the sandbox.
        services.hermes-agent.settings.providers."9router" = {
          api = "https://sphoono-vps-9router.xerus-augmented.ts.net/v1";
          key_cmd = "${lib.getExe' pkgs.coreutils "cat"} ${
            lib.escapeShellArg config.sops.secrets."api/9router-api-key".path
          }";
          transport = "chat_completions";
          discover_models = true;
        };

        # Primary-models is a 9router combo, so the default survives catalogue
        # changes and failover happens in 9router. base_url and api_mode are
        # set too: the merge into config.yaml is deep, and would otherwise
        # keep the Anthropic values a runtime `hermes model` wrote there.
        services.hermes-agent.settings.model = {
          default = "Primary-models";
          provider = "custom:9router";
          base_url = "https://sphoono-vps-9router.xerus-augmented.ts.net/v1";
          api_mode = "chat_completions";
        };

        # Hermes is the top-level assistant and delegates project work to
        # OpenCode. With the gateway off and no backend this starts no
        # daemon: it only runs the activation that merges config.yaml and
        # installs the files below.
        services.hermes-agent = {
          enable = true;

          # The host has the rootful docker CLI on PATH as well, and Hermes
          # prefers docker over podman. Force rootless Podman: root in the
          # sandbox is then this user on the host, not root.
          environment.HERMES_DOCKER_BINARY = "podman";

          # Every shell, file and code tool call runs in a sandbox container.
          # Each session gets a fresh one, removed when the session closes,
          # with only the session's attached project mounted at /workspace.
          # The OpenCode runs Hermes delegates to start in that container.
          settings.terminal = {
            backend = "docker";
            docker_image = "docker.io/nousresearch/hermes-sandbox:desktop";
            container_persistent = false;
            docker_mount_cwd_to_workspace = true;

            # Long OpenCode runs go quiet between polls; the 300 s default
            # reaps the container under them.
            lifetime_seconds = 1800;
            container_cpu = 4;
            container_memory = 8192;

            docker_volumes =
              let
                home = config.home.homeDirectory;
              in
              [
                # The wrapped OpenCode and its Home Manager config are store
                # paths and symlinks into the store.
                "/nix/store:/nix/store:ro"
                "${lib.getExe config.programs.opencode.package}:/usr/local/bin/opencode:ro"
                # The Google Workspace CLI, which the google-workspace skill
                # prefers over its Python fallback. Hermes mounts the skill's
                # OAuth token into the container by itself.
                "${lib.getExe pkgs.gws}:/usr/local/bin/gws:ro"
                "${home}/.config/opencode:/root/.config/opencode:ro"
                # The OAuth credentials. Writable, because OpenCode writes the
                # refreshed token back.
                "${home}/.local/share/opencode/auth.json:/root/.local/share/opencode/auth.json"
                # Nix, building in this user's store through the untrusted
                # daemon proxy below. The binaries are multi-call: each name
                # is a symlink to nix, which dispatches on argv[0].
                "${nixSandboxSocket}:/nix/var/nix/daemon-socket/socket"
                # NixOS's pinned flake registry, so nixpkgs#… and <nixpkgs>
                # resolve to the host's nixpkgs instead of the global one.
                "/etc/nix/registry.json:/etc/nix/registry.json:ro"
              ]
              ++ map (name: "${pkgs.nix}/bin/${name}:/usr/local/bin/${name}:ro") [
                "nix"
                "nix-build"
                "nix-instantiate"
                "nix-shell"
                "nix-store"
              ];

            # Root in the container could write /nix/var, so "auto" might pick
            # a local store over the read-only /nix/store; name the daemon.
            docker_env = {
              NIX_REMOTE = "daemon";
              NIX_CONFIG = "experimental-features = nix-command flakes";
              NIX_PATH = "nixpkgs=flake:nixpkgs";
            };
          };

          hermesHomeFiles = {
            "SOUL.md" = ./assets/SOUL.md;

            # The official optional skill, from the pinned input rather than
            # the hub, so it follows flake updates.
            "skills/autonomous-ai-agents/opencode/SKILL.md" =
              builtins.readFile "${inputs.hermes-agent}/optional-skills/autonomous-ai-agents/opencode/SKILL.md";
          };
        };

        # Sandboxes reach the host's Nix daemon only through this proxy. Root
        # in a rootless container is this user on the host, and this user is
        # in trusted-users, which Nix treats as root-equivalent; the proxy
        # forwards to the real daemon but treats its own clients as untrusted,
        # so restricted settings (sandbox, substituters, trusted keys) passed
        # from a sandbox are ignored.
        systemd.user.services.hermes-nix-daemon = {
          Unit.Description = "Untrusted Nix daemon proxy for Hermes sandboxes";
          Service = {
            ExecStartPre = [
              "${lib.getExe' pkgs.coreutils "mkdir"} -p ${builtins.dirOf nixSandboxSocket}"
              "${lib.getExe' pkgs.coreutils "rm"} -f ${nixSandboxSocket}"
            ];
            ExecStart = lib.concatStringsSep " " [
              (lib.getExe pkgs.nix)
              "daemon"
              "--extra-experimental-features daemon-trust-override"
              "--force-untrusted"
              "--store daemon"
              "--socket-path ${nixSandboxSocket}"
            ];
            Restart = "on-failure";
          };
          Install.WantedBy = [ "default.target" ];
        };

        assertions = [
          {
            assertion = config.programs.opencode.enable or false;
            message = "sphoono.development.agents.hermes delegates coding to OpenCode; include sphoono.development.agents.opencode in the same home.";
          }
        ];
      };

    hosting = {
      homeManager = {

      };
    };

    desktop = {
      includes = [
        den.aspects.sphoono.development.agents.hermes
      ];

      homeManager =
        { config, pkgs, ... }:
        let
          package = (import ./_private/package.nix { inherit inputs pkgs; }).hermesDesktop;
          hypr = import ../../../core/wm/hypr/_private/lib.nix { inherit lib; };
          apps = [
            (hypr.section "Applications" [
              (hypr.bind "SUPER + SHIFT + code:201" "Hermes Desktop" (
                hypr.exec "${lib.getExe pkgs.uwsm} app -- ${lib.getExe package}"
              ))
            ])
          ];
        in
        {
          programs.hermes-agent.desktop.enable = true;

          # OpenCode Desktop binds the same Copilot key.
          assertions = [
            {
              assertion = !(lib.elem pkgs.opencode-desktop config.home.packages);
              message = "sphoono.development.agents.hermes.desktop and sphoono.development.agents.opencode.desktop both bind the Copilot key (SUPER + SHIFT + code:201); include only one of them.";
            }
          ];

          wayland.windowManager.hyprland.settings.bind = hypr.bindsOf apps;
          xdg.configFile."hypr/keybind-index.lua".text = hypr.keybindIndex apps;
        };
    };
  };
}
