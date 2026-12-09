{ pkgs, ... }:
{
  programs.zed-editor = {
    # Zed runs prettier and its npm-installed language servers (JSON, CSS,
    # vtsls, eslint) with the first Node on PATH before downloading its own.
    extraPackages = [ pkgs.nodejs ];

    # Mirrors the Neovim options in ../../nvim/_private/default.nix. Theme and
    # fonts come from Stylix.
    userSettings = {
      # The package comes from nixpkgs; Zed cannot update a store path.
      auto_update = false;
      telemetry = {
        diagnostics = false;
        metrics = false;
      };

      vim_mode = true;
      relative_line_numbers = "enabled";
      vertical_scroll_margin = 8;
      soft_wrap = "none";
      tab_size = 2;
      hard_tabs = false;
      # Formatting is manual only (space l f), as in Neovim. Go, Rust and Zig
      # override this in Zed's defaults, so their modules switch it off again.
      format_on_save = "off";
      which_key.enabled = true;
    };
  };
}
