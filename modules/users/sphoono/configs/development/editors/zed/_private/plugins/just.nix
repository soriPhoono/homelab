{ pkgs, ... }:
{
  programs.zed-editor = {
    extensions = [ "just" ];
    extraPackages = [ pkgs.just-lsp ];
  };
}
