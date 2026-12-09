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
      # Pinned by store path, so a project's direnv shell cannot override it.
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
