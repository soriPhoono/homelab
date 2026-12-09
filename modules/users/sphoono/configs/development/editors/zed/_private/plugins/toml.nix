{ pkgs, ... }:
{
  # taplo is both the language server and the formatter.
  programs.zed-editor = {
    extensions = [ "toml" ];
    extraPackages = [ pkgs.taplo ];
  };
}
