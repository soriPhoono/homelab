_: {
  programs.nvf.settings.vim = {
    languages = {
      typescript = {
        enable = true;
        lsp.servers = [ "typescript-language-server" ];
        format = {
          enable = true;
          type = [ "prettier" ];
        };
        extraDiagnostics = {
          enable = true;
          types = [ "eslint_d" ];
        };
      };
      tsx = {
        enable = true;
        lsp.servers = [ "typescript-language-server" ];
        format = {
          enable = true;
          type = [ "prettier" ];
        };
        extraDiagnostics.enable = false;
      };
    };
  };
}
