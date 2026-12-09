{ pkgs, ... }:
{
  # bash-language-server lints with shellcheck and formats with shfmt when
  # both are on PATH.
  programs.zed-editor.extraPackages = with pkgs; [
    bash-language-server
    shellcheck
    shfmt
  ];
}
