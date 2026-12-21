{ lib, ... }:
{
  den.aspects.sphoono.core.communication.matrix = {
    homeManager =
      { pkgs, ... }:
      {
        programs.element-desktop = {
          enable = true;
          # Electron picks its secret store from XDG_CURRENT_DESKTOP and doesn't
          # recognise Hyprland, so it falls back to plain text, which Element
          # refuses. Point it at GNOME Keyring explicitly. Wrapping the cached
          # package avoids the source rebuild that overriding
          # `commandLineArgs` would cause.
          package = pkgs.symlinkJoin {
            inherit (pkgs.element-desktop) pname version meta;
            paths = [ pkgs.element-desktop ];
            nativeBuildInputs = [ pkgs.makeWrapper ];
            postBuild = ''
              wrapProgram $out/bin/element-desktop \
                --add-flags ${lib.escapeShellArg "--password-store=gnome-libsecret"}
            '';
          };
        };
      };
  };
}
