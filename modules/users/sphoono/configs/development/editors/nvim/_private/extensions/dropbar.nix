_: {
  programs.nvf.settings.vim = {
    # Breadcrumbs in the winbar. Sits alongside treesitter-context, which
    # floats the enclosing scopes over the top of the buffer instead.
    ui.dropbar-nvim.enable = true;

    keymaps = [
      {
        mode = "n";
        key = "<leader>fd";
        lua = true;
        action = "function() require('dropbar.api').pick() end";
        desc = "Pick breadcrumb";
      }
    ];
  };
}
