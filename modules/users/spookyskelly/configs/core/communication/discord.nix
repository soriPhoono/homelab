{ den, ... }:
{
  den.aspects.spookyskelly.core.communication.discord = {
    includes = [
      (den.batteries.unfree [
        "discord"
        "discord-unwrapped"
      ])
    ];
    homeManager = {
      programs.discord = {
        enable = true;
        # nixpkgs' wrapper rewrites settings.json unless module updates are
        # skipped too, replacing the Home Manager link with a plain file.
        settings.SKIP_MODULE_UPDATE = true;
      };
    };
  };
}
