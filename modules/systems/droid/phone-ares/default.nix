# sphoono's Android phone, for coding on the go: terminal, neovim, git and
# the coding agents, through nix-on-droid.
#
# First install: install the Nix-on-Droid app, let it bootstrap, then
#
#   nix-on-droid switch --flake github:soriPhoono/homelab#phone-ares
#
# Before the first switch, copy the user's age key to
# ~/.config/sops/age/keys.txt on the phone, or the git identity and SSH key
# stay encrypted.
{ den, ... }:
{
  den.hosts.aarch64-linux.phone-ares = {
    nixOnDroid.enable = true;
    users.sphoono = { };
  };

  den.aspects.phone-ares.nixOnDroid =
    { config, pkgs, ... }:
    {
      time.timeZone = "America/Chicago";
      # nix-on-droid's login shell, not a home-manager setting.
      user.shell = "${config.home-manager.config.programs.fish.package}/bin/fish";
      terminal.font = "${pkgs.nerd-fonts.sauce-code-pro}/share/fonts/truetype/NerdFonts/SauceCodePro/SauceCodeProNerdFontMono-Regular.ttf";
    };

  den.aspects."sphoono@phone-ares".includes = [
    # No NixOS host to inherit the theme from.
    den.aspects.stylix.standalone
    den.aspects.sphoono.ssh
    den.aspects.sphoono.development.editors.nvim
    den.aspects.sphoono.development.agents.claude-code
    den.aspects.sphoono.development.agents.opencode
    den.aspects.sphoono.development.tools.gh
    den.aspects.sphoono.development.tools.herdr
  ];
}
