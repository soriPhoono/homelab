{ den, ... }: {
  den.aspects.sphoono.core.google-chrome = {
    includes = [ (den.batteries.unfree [ "google-chrome" ]) ];
    homeManager.programs.google-chrome.enable = true;
  };
}
