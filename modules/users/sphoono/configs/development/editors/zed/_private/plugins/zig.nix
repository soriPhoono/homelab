{ pkgs, ... }:
{
  programs.zed-editor = {
    extensions = [ "zig" ];
    extraPackages = [ pkgs.zls ];
    userSettings.languages.Zig.format_on_save = "off";
  };
}
