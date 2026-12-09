{ pkgs, ... }:
{
  programs.zed-editor = {
    extensions = [ "dockerfile" ];
    extraPackages = [ pkgs.docker-language-server ];
  };
}
