# Noctalia v5: bar, launcher, notifications, OSD, lock screen, idle, wallpaper
# and screenshots. Settings here are the declarative base layer; anything
# changed in the GUI lands in ~/.local/state/noctalia/settings.toml and wins.
# Colours, theme mode and font come from the Stylix noctalia target.
# Each compositor's integration (autostart, keybinds, layer rules) lives in a
# guarded block below, so this aspect stays usable from any window manager.
{ inputs, lib, ... }:
let
  toLua = lib.generators.toLua { };
in
{
  flake-file.inputs.work-clock-plugin = {
    url = "github:soriPhoono/community-plugins?ref=feat/work-clock";
    flake = false;
  };

  den.aspects.sphoono.core.wm.shells.noctalia = {
    homeManager =
      { config, pkgs, ... }:
      let
        noctalia = lib.getExe config.programs.noctalia.package;
        msg = command: "hl.dsp.exec_cmd(${toLua "${noctalia} msg ${command}"})";

        # Hyprland bind helpers, shared so these binds also carry descriptions
        # and cheatsheet sections.
        hypr = import ../hypr/_private/lib.nix { inherit lib; };
        bind =
          keys: description: command:
          hypr.bind keys description (msg command);
        bindWith =
          keys: description: command: opts:
          hypr.bindWith keys description (msg command) opts;

        cheatsheet = "kenn/keybind-cheatsheet";

        # A path plugin source is a directory of plugin directories, each named
        # after the second half of its id; the fork is a monorepo, so expose
        # only the plugins used here.
        homelabPlugins = pkgs.runCommandLocal "noctalia-homelab-plugins" { } ''
          mkdir -p $out
          cp -r ${inputs.work-clock-plugin}/work-clock $out/work-clock
          cp -r ${inputs.work-clock-plugin}/keybind-cheatsheet $out/keybind-cheatsheet
        '';
        locked = {
          locked = true;
        };
        lockedRepeating = {
          locked = true;
          repeating = true;
        };

        hyprSections = [
          (hypr.section "Shell" [
            (bind "SUPER + A" "Launcher" "panel-toggle launcher")
            (bind "SUPER + Tab" "Control center" "panel-toggle control-center")
            (bind "SUPER + V" "Clipboard history" "panel-toggle clipboard")
            (bind "SUPER + Escape" "Session menu" "panel-toggle session")
            (bind "SUPER + Space" "Lock screen" "session lock")
            (bind "ALT + Tab" "Window switcher" "window-switcher hold")
            (bind "SUPER + H" "Keybind cheatsheet" "panel-toggle ${cheatsheet}:cheatsheet")
          ])

          (hypr.section "Screenshots" [
            (bind "Print" "Screenshot screen" "screenshot-fullscreen")
            (bind "SUPER + Print" "Screenshot region" "screenshot-region")
            (bind "SUPER + SHIFT + Print" "Screenshot and annotate" "screenshot-annotate")
          ])

          (hypr.section "Media and hardware" [
            (bindWith "XF86AudioRaiseVolume" "Volume up" "volume-up" lockedRepeating)
            (bindWith "XF86AudioLowerVolume" "Volume down" "volume-down" lockedRepeating)
            (bindWith "XF86AudioMute" "Mute" "volume-mute" locked)
            (bindWith "XF86AudioMicMute" "Mute microphone" "mic-mute" locked)
            (bindWith "XF86MonBrightnessUp" "Brightness up" "brightness-up" lockedRepeating)
            (bindWith "XF86MonBrightnessDown" "Brightness down" "brightness-down" lockedRepeating)
            (bindWith "XF86KbdBrightnessUp" "Keyboard backlight up" "keyboard-backlight-up" lockedRepeating)
            (bindWith "XF86KbdBrightnessDown" "Keyboard backlight down" "keyboard-backlight-down"
              lockedRepeating
            )
            (bindWith "XF86AudioPlay" "Play or pause" "media toggle" locked)
            (bindWith "XF86AudioPrev" "Previous track" "media previous" locked)
            (bindWith "XF86AudioNext" "Next track" "media next" locked)
          ])
        ];
      in
      {
        # The Stylix target writes only a dark variant of its palette, but maps
        # the default "either" polarity to light mode, which that palette lacks.
        stylix.targets.noctalia.polarity.override = "dark";

        programs.noctalia = {
          enable = true;
          settings = {
            shell = {
              time_format = "{:%I:%M %p}";
              date_format = "%A, %x";
              show_location = true;
              clipboard_enabled = true;
              password_style = "default";
              settings_show_advanced = true;
              avatar_path = "${config.home.homeDirectory}/.face";
              # Noctalia runs under uwsm, so launched apps get their own units
              # and survive a shell restart.
              launch_apps_as_systemd_services = true;

              # Black rounded overlays at each screen corner, 32px radius by
              # default.
              screen_corners.enabled = true;

              # Noctalia's native polkit agent answers authorization prompts;
              # no other agent runs in the session, and polkitd itself comes
              # from security.polkit in the desktop aspect.
              polkit_agent = true;

              panel = {
                transparency_mode = "glass";
                borders = true;
                launcher_placement = "floating";
                clipboard_placement = "floating";
                control_center_placement = "attached";
                session_placement = "attached";
              };

              # Restating the default five actions; logout goes through uwsm so
              # the session's units stop cleanly.
              session.actions = [
                { action = "lock"; }
                {
                  action = "logout";
                  command = "${lib.getExe pkgs.uwsm} stop";
                }
                { action = "lock_and_suspend"; }
                { action = "reboot"; }
                {
                  action = "shutdown";
                  variant = "destructive";
                }
              ];
            };

            # Detect the location from the IP address via noctalia.dev, for
            # weather and the night light schedule.
            location.auto_locate = true;

            wallpaper = {
              enabled = true;
              directory = "${config.home.homeDirectory}/Shared Directory/Pictures/Wallpapers";
              transition_on_startup = true;
              automation = {
                enabled = true;
                recursive = true;
              };
            };

            bar.main = {
              position = "top";
              radius = 12;
              padding = 14;
              widget_spacing = 6;
              scale = 1.0;
              shadow = true;
              auto_hide = false;
              reserve_space = true;
              capsule = true;
              start = [
                "launcher"
                # The work-clock plugin widget instance, named by the GUI.
                "widget_2"
                "workspaces"
                "cpu"
                "temp"
                "ram"
              ];
              center = [ "media" ];
              end = [
                "tray"
                "network"
                "bluetooth"
                "battery"
                "volume"
                "notifications"
                "clock"
                "session"
              ];
            };

            plugins = {
              enabled = [
                "soriphoono/work-clock"
                cheatsheet
              ];
              source = [
                {
                  name = "homelab";
                  kind = "path";
                  location = "${homelabPlugins}";
                }
              ];
            };

            # Descriptions come live from `hyprctl binds -j`; categories come
            # from the index the Hyprland binds write next to the config.
            plugin_settings."kenn/keybind-cheatsheet" = {
              compositor = "hyprland";
              hyprland_parser = "lua";
              hyprland_lua_config = "${config.xdg.configHome}/hypr/keybind-index.lua";
            };

            widget.widget_2.type = "soriphoono/work-clock:widget";

            plugin_settings."soriphoono/work-clock" = {
              auto-start-breaks = true;
              use-bundled-alarm-sound = true;
            };

            dock = {
              enabled = false;
            };

            notification = {
              enable_daemon = true;
              show_app_name = true;
              show_actions = true;
              layer = "top";
              scale = 1.0;
              offset_x = 20;
              offset_y = 8;
              # The bundled alarm replaces the default notification sound,
              # which would otherwise play on top of it.
              filter.pomodoro = {
                match = "noctalia";
                match_content = "Pomodoro Timer";
                play_sound = false;
              };
            };

            osd = {
              position = "top_right";
              orientation = "horizontal";
              scale = 1.0;
              offset_x = 20;
              offset_y = 8;
              kinds = {
                volume = true;
                volume_output = true;
                volume_input = true;
                brightness = true;
                keyboard_backlight = true;
                wifi = true;
                bluetooth = true;
                power_profile = true;
                caffeine = true;
                dnd = true;
                lock_keys = true;
                keyboard_layout = true;
              };
            };

            lockscreen = {
              blurred_desktop = true;
              blur_intensity = 0.5;
              tint_intensity = 0.3;
            };

            # One login box per output, placed in that output's pixel space.
            lockscreen_widgets = {
              enabled = true;
              schema_version = 2;
              grid = {
                cell_size = 16;
                major_interval = 4;
                visible = true;
              };
            };

            system.monitor = {
              enabled = true;
              cpu_poll_seconds = 2.0;
              gpu_poll_seconds = 5.0;
              memory_poll_seconds = 2.0;
              network_poll_seconds = 3.0;
              disk_poll_seconds = 10.0;
            };

            brightness = {
              enable_ddcutil = true;
            };

            audio = {
              enable_overdrive = false;
              enable_sounds = true;
              sound_volume = 0.5;
            };

            nightlight = {
              enabled = true;
              # Hold the night temperature all day, ignoring the schedule.
              force = true;
              temperature_day = 6500;
              temperature_night = 4000;
            };

            idle = {
              behavior_order = [
                "lock"
                "screen-off"
              ];
              behavior = {
                lock = {
                  action = "lock";
                  command = "noctalia:session lock";
                  timeout = 600.0;
                  enabled = true;
                };
                screen-off = {
                  action = "screen_off";
                  resume_command = "noctalia:dpms-on";
                  timeout = 660.0;
                  enabled = true;
                };
              };
            };

            calendar = {
              enabled = true;
              refresh_minutes = 15;
              account.personal_google.type = "google";
            };

            # Stylix themes the other applications; noctalia's own templates
            # would fight it.
            theme.templates = {
              enable_builtin_templates = false;
              enable_community_templates = false;
            };
          };
        };

        wayland.windowManager.hyprland.settings = lib.mkIf config.wayland.windowManager.hyprland.enable {
          on = [
            {
              _args = [
                "hyprland.start"
                (lib.generators.mkLuaInline ''
                  function()
                    hl.exec_cmd(${toLua "${lib.getExe pkgs.uwsm} app -- ${noctalia}"})
                  end'')
              ];
            }
            # The cheatsheet reads binds once and keeps a cache, so a switch
            # that changes binds leaves it stale. Refresh it whenever Hyprland
            # reloads its config; before noctalia is up this simply fails.
            {
              _args = [
                "config.reloaded"
                (lib.generators.mkLuaInline ''
                  function()
                    hl.exec_cmd(${toLua "${noctalia} msg plugin ${cheatsheet}:data all refresh"})
                  end'')
              ];
            }
          ];

          layer_rule = [
            {
              name = "noctalia";
              match.namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$";
              no_anim = true;
              ignore_alpha = 0.5;
              blur = true;
              blur_popups = true;
            }
            {
              match.namespace = "noctalia:regionSelector";
              no_anim = true;
            }
          ];

          # The settings window is noctalia's own, not an application rule.
          window_rule = [
            {
              match.class = "dev.noctalia.Noctalia";
              float = true;
              size = [
                1080
                920
              ];
            }
          ];

          bind = hypr.bindsOf hyprSections;
        };

        xdg.configFile."hypr/keybind-index.lua" = lib.mkIf config.wayland.windowManager.hyprland.enable {
          text = hypr.keybindIndex hyprSections;
        };
      };
  };
}
