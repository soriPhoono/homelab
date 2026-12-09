{ pkgs, ... }:
{
  programs.zed-editor = {
    extensions = [ "golangci-lint" ];
    extraPackages = with pkgs; [
      gopls
      golangci-lint
      golangci-lint-langserver
    ];
    userSettings = {
      # gopls formats with gofumpt; Zed already organises imports on format.
      lsp.gopls.initialization_options.gofumpt = true;
      languages.Go.format_on_save = "off";
    };
  };
}
