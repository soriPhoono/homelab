{ lib, pkgs, ... }:
let
  yamlls = lib.getExe pkgs.yaml-language-server;
in
{
  programs.zed-editor = {
    extensions = [ "helm" ];

    userSettings = {
      lsp = {
        yaml-language-server = {
          binary = {
            path = yamlls;
            arguments = [ "--stdio" ];
          };
          # Files under this schema are validated by apiVersion and kind, with
          # custom resources such as Flux's looked up in the CRDs catalog. Other
          # YAML gets a false warning, so match only manifest directories.
          settings.yaml.schemas.kubernetes =
            map (dir: "**/${dir}/**/*.{yaml,yml}") [
              "clusters"
              "k8s"
              "kubernetes"
              "manifests"
            ]
            ++ [ "!**/*values*.{yaml,yml}" ]; # Helm values
        };

        helm = {
          binary = {
            path = lib.getExe pkgs.helm-ls;
            arguments = [ "serve" ];
          };
          settings.yamlls.path = yamlls;
        };
      };

      # Chart templates share the .yaml suffix with ordinary YAML.
      file_types.Helm = [ "**/charts/**/templates/**/*.{yaml,yml}" ];
    };
  };
}
