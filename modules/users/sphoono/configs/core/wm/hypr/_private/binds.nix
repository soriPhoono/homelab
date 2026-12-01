# Global keybinds. Hyprland owns its keymap; only the noctalia shell adds its
# own binds, from its aspect. Modal actions live in ./submaps.nix.
{
  lib,
  config,
  pkgs,
  ...
}:
let
  inherit (import ./lib.nix { inherit lib; })
    bind
    bindWith
    bindsOf
    directions
    exec
    forDirections
    keybindIndex
    section
    ;

  uwsm = lib.getExe pkgs.uwsm;
  app = command: exec "${uwsm} app -- ${command}";
  terminal = lib.getExe config.programs.ghostty.package;

  # SUPER+1..9 map to workspaces 1..9 and SUPER+0 to workspace 10.
  workspaces = map (n: {
    key = toString (lib.mod n 10);
    ws = toString n;
  }) (lib.range 1 10);

  sections = [
    (section "Windows" [
      (bind "SUPER + Q" "Close window" "hl.dsp.window.close()")
      (bind "SUPER + T" "Toggle floating" "hl.dsp.window.float()")
      (bind "SUPER + SHIFT + T" "Toggle fullscreen" "hl.dsp.window.fullscreen()")
      (bind "SUPER + P" "Pin window" "hl.dsp.window.pin()")
      (bindWith "SUPER + mouse:272" "Drag window" "hl.dsp.window.drag()" { mouse = true; })
      (bindWith "SUPER + mouse:273" "Resize window with mouse" "hl.dsp.window.resize()" { mouse = true; })
    ])

    # -- Focus on the arrows only, so SUPER + H stays free for the keybind
    # cheatsheet; swap takes both vim keys and arrows --
    (section "Focus" (
      map (
        d: bind "SUPER + ${d.name}" "Focus ${d.name}" "hl.dsp.focus({direction = '${d.dir}'})"
      ) directions
      ++ forDirections (
        d: key:
        bind "SUPER + SHIFT + ${key}" "Swap window ${d.name}" "hl.dsp.window.swap({direction = '${d.dir}'})"
      )
    ))

    (section "Modes" [
      (bind "SUPER + R" "Resize mode" "hl.dsp.submap('resize')")
      (bind "SUPER + G" "Group mode" "hl.dsp.submap('group')")
      (bind "SUPER + W" "Window actions mode" "hl.dsp.submap('window')")
    ])

    # -- Switch, move and follow, move silently --
    (section "Workspaces" (
      lib.concatMap (w: [
        (bind "SUPER + ${w.key}" "Focus workspace ${w.ws}" "hl.dsp.focus({workspace = '${w.ws}'})")
        (bind "SUPER + SHIFT + ${w.key}" "Move window to workspace ${w.ws}"
          "hl.dsp.window.move({workspace = '${w.ws}', follow = true})"
        )
        (bind "SUPER + CTRL + ${w.key}" "Send window to workspace ${w.ws}"
          "hl.dsp.window.move({workspace = '${w.ws}', follow = false})"
        )
      ]) workspaces
      ++ [
        (bind "SUPER + mouse_down" "Next workspace" "hl.dsp.focus({workspace = 'e+1'})")
        (bind "SUPER + mouse_up" "Previous workspace" "hl.dsp.focus({workspace = 'e-1'})")
        (bind "SUPER + grave" "Toggle scratchpad" "hl.dsp.workspace.toggle_special('scratchpad')")
        (bind "SUPER + SHIFT + grave" "Move window to scratchpad"
          "hl.dsp.window.move({workspace = 'special:scratchpad'})"
        )
      ]
    ))

    (section "Applications" (
      [
        (bind "SUPER + Return" "Terminal" (app terminal))
        (bind "SUPER + E" "File manager" (app (lib.getExe config.programs.luciole.package)))
        (bind "SUPER + SHIFT + E" "Terminal file manager" (
          app "${terminal} -e ${lib.getExe config.programs.yazi.package}"
        ))
      ]
      # The browser module only exists when sphoono.core is included.
      ++ lib.optional (config.programs ? zen-browser) (
        bind "SUPER + B" "Browser" (app (lib.getExe config.programs.zen-browser.package))
      )
    ))

    (section "Session" [
      (bind "SUPER + SHIFT + Escape" "Log out" (exec "${uwsm} stop"))
    ])
  ];
in
{
  wayland.windowManager.hyprland.settings.bind = bindsOf sections;
  xdg.configFile."hypr/keybind-index.lua".text = keybindIndex sections;
}
