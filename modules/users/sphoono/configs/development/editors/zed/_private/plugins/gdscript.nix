{ pkgs, ... }:
{
  programs.zed-editor = {
    # The extension bridges to the Godot editor's LSP on 127.0.0.1:6005 with
    # nc, so the editor must be running with the project open.
    extensions = [ "gdscript" ];
    # The Godot templates format with gdtoolkit; the project's copy wins from
    # the direnv shell, this is the fallback.
    extraPackages = with pkgs; [
      gdtoolkit_4
      netcat
    ];
    userSettings.languages.GDScript.formatter.external = {
      command = "gdformat";
      arguments = [ "-" ];
    };
  };
}
