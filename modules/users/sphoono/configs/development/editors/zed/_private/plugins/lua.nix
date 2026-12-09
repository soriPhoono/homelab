{ pkgs, ... }:
{
  programs.zed-editor = {
    extensions = [ "lua" ];
    extraPackages = [ pkgs.lua-language-server ];
  };
}
