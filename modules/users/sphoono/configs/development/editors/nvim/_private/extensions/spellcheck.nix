_: {
  programs.nvf.settings.vim.spellcheck = {
    enable = true;
    languages = [ "en" ];
    # Read-only and picker buffers are not prose.
    ignoredFiletypes = [
      "toggleterm"
      "alpha"
      "neo-tree"
      "TelescopePrompt"
      "Trouble"
      "lazy"
      "mason"
    ];
    # extraSpellWords is disabled until nvf sets HOME in its spellfile builder:
    # Neovim 0.13 exits 1 under the build sandbox's unwritable HOME, failing
    # nvf-compile-spellfiles. Restore this list once nvf is fixed.
    # extraSpellWords."en.utf-8" = [
    #   "nvf"
    #   "sphoono"
    #   "homelab"
    #   "tailnet"
    #   "neovim"
    #   "nixpkgs"
    #   "NixOS"
    #   "sops"
    #   "treefmt"
    #   "direnv"
    #   "Obsidian"
    #   "markdownlint"
    # ];
  };
}
