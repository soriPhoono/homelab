# Helpers for writing Hyprland Lua settings through Home Manager.
#
# Each value renders as one `hl.bind(...)` call: `_args` becomes a Lua
# multi-argument call and `mkLuaInline` passes the dispatcher through as a
# raw Lua expression. Every bind carries a description, which `hyprctl binds`
# reports and the noctalia keybind cheatsheet displays.
{ lib }:
rec {
  lua = lib.generators.mkLuaInline;
  toLua = lib.generators.toLua { };

  bindWith = keys: description: dispatcher: opts: {
    _args = [
      keys
      (lua dispatcher)
      (opts // { inherit description; })
    ];
  };

  bind =
    keys: description: dispatcher:
    bindWith keys description dispatcher { };

  exec = command: "hl.dsp.exec_cmd(${toLua command})";

  # A named group of binds. The cheatsheet takes its categories from Lua
  # comments, which Home Manager's generated config cannot carry, so
  # `keybindIndex` writes them to a separate file that Hyprland never loads.
  section = name: binds: { inherit name binds; };

  bindsOf = sections: lib.concatMap (s: s.binds) sections;

  keybindIndex = lib.concatMapStrings (
    s:
    "-- 1. ${s.name}\n"
    + lib.concatMapStrings (d: "_ = { description = ${toLua d} }\n") (
      lib.unique (map (b: (lib.last b._args).description) s.binds)
    )
  );

  # Every direction is reachable from both the vim keys and the arrow keys.
  directions = [
    {
      keys = [
        "h"
        "left"
      ];
      dir = "l";
      name = "left";
      x = -1;
      y = 0;
    }
    {
      keys = [
        "j"
        "down"
      ];
      dir = "d";
      name = "down";
      x = 0;
      y = 1;
    }
    {
      keys = [
        "k"
        "up"
      ];
      dir = "u";
      name = "up";
      x = 0;
      y = -1;
    }
    {
      keys = [
        "l"
        "right"
      ];
      dir = "r";
      name = "right";
      x = 1;
      y = 0;
    }
  ];

  # One bind per key of every direction: f receives the direction and a key.
  forDirections = f: lib.concatMap (d: map (key: f d key) d.keys) directions;
}
