{
  den.aspects.sphoono.core.wm.supporting.ghostty = {
    homeManager = {
      programs.ghostty.enable = true;
      xdg.mimeApps.defaultApplications =
        let
          terminal = [ "com.mitchellh.ghostty.desktop" ];
        in
        {
          "x-scheme-handler/terminal" = terminal;
          "application/x-terminal-emulator" = terminal;
        };
    };
  };
}
