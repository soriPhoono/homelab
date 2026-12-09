{ pkgs, ... }:
{
  # yaml-language-server is set up in kubernetes.nix. The project templates
  # format YAML with yamlfmt in treefmt, so the editor uses it too; the
  # project's own yamlfmt wins when direnv puts it on PATH.
  programs.zed-editor = {
    extraPackages = [ pkgs.yamlfmt ];
    userSettings.languages.YAML.formatter.external = {
      command = "yamlfmt";
      arguments = [ "-" ];
    };
  };
}
