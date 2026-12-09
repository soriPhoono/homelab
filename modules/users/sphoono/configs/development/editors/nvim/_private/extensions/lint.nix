{ lib, pkgs, ... }:
let
  inherit (lib.generators) mkLuaInline;
in
{
  # Linters for filetypes nvf's language modules do not lint. The rest come
  # from `languages.enableExtraDiagnostics` in languages/common.nix.
  programs.nvf.settings = {
    mnw.extraBinPath = with pkgs; [
      actionlint
      tflint
      yamllint
    ];

    vim = {
      diagnostics.nvim-lint = {
        enable = true;
        linters_by_ft = {
          yaml = [ "yamllint" ];
          terraform = [ "tflint" ];
          fish = [ "fish" ];
        };
      };

      # actionlint only understands workflow files, so it runs by path rather
      # than by filetype.
      autocmds = [
        {
          event = [ "BufWritePost" ];
          pattern = [
            "*/.github/workflows/*.yml"
            "*/.github/workflows/*.yaml"
          ];
          callback = mkLuaInline ''
            function()
              require("lint").try_lint("actionlint")
            end
          '';
        }
      ];
    };
  };

  # A lenient fallback for repositories without a .yamllint of their own,
  # which takes precedence over this file.
  xdg.configFile."yamllint/config".text = ''
    extends: relaxed
  '';
}
