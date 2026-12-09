{ pkgs, ... }:
{
  # clangd formats with clang-format and runs clang-tidy checks itself.
  programs.zed-editor.extraPackages = [ pkgs.clang-tools ];
}
