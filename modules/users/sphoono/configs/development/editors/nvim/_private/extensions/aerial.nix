_: {
  programs.nvf.settings.vim = {
    # Symbol outline sidebar, toggled with gO (nvf's default, replacing the
    # built-in gO that lists document symbols in the location list).
    utility.outline.aerial-nvim = {
      enable = true;
      setupOpts = {
        backends = [
          "lsp"
          "treesitter"
          "markdown"
          "man"
        ];
        layout.default_direction = "prefer_right";
        # Follow the cursor in the outline.
        highlight_on_jump = 300;
        autojump = false;
      };
    };
  };
}
