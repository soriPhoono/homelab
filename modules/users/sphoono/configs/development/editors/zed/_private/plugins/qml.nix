{ pkgs, ... }:
{
  # Quickshell configs (Noctalia) are QML. qmlls finds Quickshell's types
  # through a `.qmlls.ini` next to shell.qml, which Quickshell writes itself.
  programs.zed-editor = {
    extensions = [ "qml" ];
    extraPackages = [ pkgs.kdePackages.qtdeclarative ];
  };
}
