{ den, ... }:
{
  den.aspects.desktop.security.sandboxing = {
    includes = [ den.aspects.desktop ];
    nixos =
      {
        pkgs,
        ...
      }:
      let
        discordCommonProfile = pkgs.writeText "discord-common.profile" (
          builtins.replaceStrings [ "ignore apparmor" ] [ "apparmor" ] (
            builtins.readFile "${pkgs.firejail}/etc/firejail/discord-common.profile"
          )
        );
        discordProfile = pkgs.writeText "discord.profile" (
          builtins.replaceStrings [ "include discord-common.profile" ] [ "include ${discordCommonProfile}" ] (
            builtins.readFile "${pkgs.firejail}/etc/firejail/discord.profile"
          )
        );
      in
      {
        security.apparmor = {
          enable = true;
          packages = [ pkgs.firejail ];
          policies = {
            firejail-default = {
              state = "complain";
              path = "${pkgs.firejail}/etc/apparmor.d/firejail-default";
            };
          };
        };
        programs.firejail = {
          enable = true;
          wrappedBinaries.discord = {
            executable = "${pkgs.discord}/bin/Discord";
            desktop = "${pkgs.discord}/share/applications/discord.desktop";
            profile = discordProfile;
          };
        };
        environment = {
          systemPackages = [ pkgs.bubblewrap ];
        };
      };
  };
}
