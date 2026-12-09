{
  programs.nvf.settings.vim.languages.docker = {
    enable = true;
    # hadolint, the only Docker diagnostics provider, fails to build on
    # nixpkgs 0239e85: language-docker and spdx reject the package set's
    # time and Cabal-syntax versions. Re-enable once nixpkgs fixes it.
    extraDiagnostics.enable = false;
  };
}
