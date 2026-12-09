{ pkgs, ... }:
{
  # marksman for links and headings; Zed formats Markdown with prettier, as
  # this repo's treefmt does.
  programs.zed-editor = {
    extensions = [ "marksman" ];
    extraPackages = [ pkgs.marksman ];
  };
}
