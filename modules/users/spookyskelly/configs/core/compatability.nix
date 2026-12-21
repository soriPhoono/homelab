{
  den.aspects.spookyskelly.core.compatibility = {
    homeManager =
      {
        pkgs,
        ...
      }:
      {
        home.packages = [
          pkgs.wineWow64Packages.waylandFull
        ];
      };
  };
}
