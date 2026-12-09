{ pkgs, ... }:
{
  programs.zed-editor = {
    # extraPackages is a PATH suffix, so the toolchain a project pins in its
    # direnv shell wins; this is the fallback outside a project.
    extraPackages = [ pkgs.rust-analyzer ];
    userSettings.languages.Rust.format_on_save = "off";
  };
}
