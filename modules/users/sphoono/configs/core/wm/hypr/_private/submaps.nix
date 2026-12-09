# Modal keymaps, entered from ./binds.nix. Every submap leaves on Escape or
# Return, and a trailing catch-all resets on any other key so it can never
# trap the keyboard.
{ lib, ... }:
let
  inherit (import ./lib.nix { inherit lib; })
    bind
    bindWith
    bindsOf
    forDirections
    keybindIndex
    section
    ;

  step = 20;
  repeating = {
    repeating = true;
  };

  # Descriptions name the mode, so the cheatsheet files each under its own
  # section.
  leave = mode: [
    (bind "escape" "Leave ${mode} mode" "hl.dsp.submap('reset')")
    (bind "Return" "Leave ${mode} mode (Return)" "hl.dsp.submap('reset')")
    (bind "catchall" "Leave ${mode} mode (any other key)" "hl.dsp.submap('reset')")
  ];

  # Resize the active window; SHIFT moves a floating one instead.
  resize = section "Resize mode (SUPER + R)" (
    forDirections (
      d: key:
      bindWith key "Grow or shrink ${d.name}"
        "hl.dsp.window.resize({x = ${toString (d.x * step)}, y = ${toString (d.y * step)}, relative = true})"
        repeating
    )
    ++ forDirections (
      d: key:
      bindWith "SHIFT + ${key}" "Move floating window ${d.name}"
        "hl.dsp.window.move({x = ${toString (d.x * step)}, y = ${toString (d.y * step)}, relative = true})"
        repeating
    )
    ++ leave "resize"
  );

  # Tabbed groups: G toggles, a direction joins the neighbouring group,
  # SHIFT+direction leaves it, Tab cycles and X locks.
  group = section "Group mode (SUPER + G)" (
    [
      (bind "g" "Toggle group" "hl.dsp.group.toggle()")
      (bind "Tab" "Next tab in group" "hl.dsp.group.next()")
      (bind "SHIFT + Tab" "Previous tab in group" "hl.dsp.group.prev()")
      (bind "x" "Lock group" "hl.dsp.group.lock_active({action = 'toggle'})")
    ]
    ++ forDirections (
      d: key: bind key "Join group ${d.name}" "hl.dsp.window.move({into_group = '${d.dir}'})"
    )
    ++ forDirections (
      d: key:
      bind "SHIFT + ${key}" "Leave group ${d.name}" "hl.dsp.window.move({out_of_group = '${d.dir}'})"
    )
    ++ leave "group"
  );

  # One-shot window and layout actions; the submap closes after each.
  window = section "Window actions mode (SUPER + W)" (
    [
      (bind "c" "Center window" "hl.dsp.window.center()")
      (bind "s" "Toggle split direction" "hl.dsp.layout('togglesplit')")
      (bind "p" "Toggle pseudotiling" "hl.dsp.window.pseudo()")
      (bind "o" "Toggle opacity" "hl.dsp.window.set_prop({prop = 'opaque', value = 'toggle'})")
    ]
    ++ leave "window actions"
  );
in
{
  wayland.windowManager.hyprland.submaps = {
    resize.settings.bind = bindsOf [ resize ];
    group.settings.bind = bindsOf [ group ];
    window = {
      onDispatch = "reset";
      settings.bind = bindsOf [ window ];
    };
  };

  xdg.configFile."hypr/keybind-index.lua".text = keybindIndex [
    resize
    group
    window
  ];
}
