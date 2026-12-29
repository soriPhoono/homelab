{ pkgs, ... }: {
  # Discord rich presence. The defaults publish the project and file names, so
  # the activity text is generic.
  programs.nvf.settings.vim = {
    presence.cord-nvim = {
      enable = true;
      setupOpts.text = {
        workspace = "In a project";
        viewing = "Viewing a file";
        editing = "Editing a file";
      };
    };

    # nvf's bundled cord-nvim still pins v2.3.29 without the Rust fix.
    # nixpkgs' package carries upstream f76c0b5 (From<ParseError> removal).
    # Keep nvf's auto-update patch on top.
    pluginOverrides.cord-nvim = pkgs.vimPlugins.cord-nvim.overrideAttrs (old: {
      postPatch = (old.postPatch or "") + ''
        substituteInPlace lua/cord/api/config/init.lua \
          --replace-fail "update = 'fetch'," "update = 'none'," \
          --replace-fail "auto_update = true," "auto_update = false,"
      '';
    });
  };
}
