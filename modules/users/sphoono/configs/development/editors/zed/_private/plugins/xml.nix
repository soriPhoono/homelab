{ pkgs, ... }:
{
  programs.zed-editor = {
    extensions = [ "xml" ];
    extraPackages = [ pkgs.lemminx ];
  };
}
