{ den, ... }:
{
  den.aspects.sphoono.core.communication.discord = {
    includes = [
      (den.batteries.unfree [
        "discord"
        "discord-unwrapped"
      ])
    ];
    homeManager = {
      programs.discord.enable = true;
    };
  };
}
