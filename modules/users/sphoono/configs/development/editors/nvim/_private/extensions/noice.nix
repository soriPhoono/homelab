{
  programs.nvf.settings.vim.ui.noice = {
    enable = true;
    # blink.cmp shows signature help (blink-cmp.nix); two popups would stack.
    setupOpts.lsp.signature.enabled = false;
  };
}
