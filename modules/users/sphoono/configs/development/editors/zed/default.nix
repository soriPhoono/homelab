{
  den.aspects.sphoono.development.editors.zed = {
    homeManager =
      { lib, pkgs, ... }:
      let
        hypr = import ../../../core/wm/hypr/_private/lib.nix { inherit lib; };
        apps = [
          (hypr.section "Applications" [
            (hypr.bind "SUPER + C" "Zed editor" (
              hypr.exec "${lib.getExe pkgs.uwsm} app -- ${lib.getExe pkgs.zed-editor}"
            ))
          ])
        ];
      in
      {
        imports = [
          ./_private
        ];

        programs.zed-editor = {
          enable = true;
          mutableUserDebug = false;
          mutableUserKeymaps = false;
          mutableUserSettings = false;
          mutableUserTasks = false;
        };

        wayland.windowManager.hyprland.settings.bind = hypr.bindsOf apps;
        xdg.configFile."hypr/keybind-index.lua".text = hypr.keybindIndex apps;
      };
  };
}
