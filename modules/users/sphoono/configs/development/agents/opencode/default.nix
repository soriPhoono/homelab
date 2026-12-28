{ inputs, ... }: {
  # Inputs the opencode aspect consumes. nix-skills does not index
  # sufficiently large skill repos, so they are also added manually
  flake-file.inputs = {
    awesome-ai-agent-skills = {
      url = "github:seb1n/awesome-ai-agent-skills";
      flake = false;
    };
    awesome-copilot = {
      url = "github:github/awesome-copilot";
      flake = false;
    };
    mattpocock-skills = {
      url = "github:mattpocock/skills";
      flake = false;
    };
    nix-skills.url = "github:sudosubin/nix-skills";
  };

  den.aspects.sphoono.development.agents.opencode = {
    homeManager =
      { lib, pkgs, ... }:
      {
        imports = [
          (import ./_private { inherit inputs lib pkgs; })
        ];

        nixpkgs.overlays = [ inputs.nix-skills.overlays.default ];
      };
  };

  # OpenCode Desktop, for hosts with a desktop. It reads the same
  # ~/.config/opencode as the CLI, so it shares the settings, providers, MCP
  # servers, skills and plugin above.
  den.aspects.sphoono.development.agents.opencode.desktop.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      desktop = pkgs.opencode-desktop;
      hypr = import ../../../core/wm/hypr/_private/lib.nix { inherit lib; };
      apps = [
        (hypr.section "Applications" [
          # The Copilot key sends Super_L + Shift_L + F23. F23 is xkb keycode
          # 201, which the default keymap maps to XF86TouchpadOff, so match
          # the raw keycode rather than a keysym.
          (hypr.bind "SUPER + SHIFT + code:201" "OpenCode Desktop" (
            hypr.exec "${lib.getExe pkgs.uwsm} app -- ${lib.getExe desktop}"
          ))
        ])
      ];
    in
    {
      home.packages = [ desktop ];

      # Hermes Desktop binds the same Copilot key. `or false` covers homes
      # that do not import the hermes-agent module at all.
      assertions = [
        {
          assertion = !(config.programs.hermes-agent.desktop.enable or false);
          message = "sphoono.development.agents.opencode.desktop and sphoono.development.agents.hermes.desktop both bind the Copilot key (SUPER + SHIFT + code:201); include only one of them.";
        }
      ];

      wayland.windowManager.hyprland.settings.bind = hypr.bindsOf apps;
      xdg.configFile."hypr/keybind-index.lua".text = hypr.keybindIndex apps;
    };
}
