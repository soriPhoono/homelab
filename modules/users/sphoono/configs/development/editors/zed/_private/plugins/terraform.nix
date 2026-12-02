{ lib, pkgs, ... }:
let
  language.formatter.external = {
    command = lib.getExe pkgs.opentofu;
    arguments = [
      "fmt"
      "-"
    ];
  };
in
{
  programs.zed-editor = {
    # Covers .tf, .tofu and .tfvars. The terraform extension claims the same
    # suffixes, so only one of the two can be installed.
    extensions = [ "opentofu" ];

    userSettings = {
      # A store path also reaches the Hyprland bind, which runs the unwrapped
      # package and so would miss extraPackages.
      lsp.tofu-ls.binary = {
        path = lib.getExe pkgs.tofu-ls;
        arguments = [ "serve" ];
      };

      languages = {
        "OpenTofu" = language;
        "OpenTofu Vars" = language;
      };
    };
  };
}
