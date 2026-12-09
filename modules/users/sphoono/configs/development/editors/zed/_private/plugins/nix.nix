{ pkgs, ... }:
{
  programs.zed-editor = {
    extensions = [ "nix" ];
    extraPackages = with pkgs; [
      nil
      nixfmt
    ];
    userSettings.languages.Nix = {
      language_servers = [
        "nil"
        "!nixd"
        "..."
      ];
      # Matches the nixfmt treefmt uses on this repo (flake-system/treefmt.nix).
      formatter.external.command = "nixfmt";
    };
  };
}
