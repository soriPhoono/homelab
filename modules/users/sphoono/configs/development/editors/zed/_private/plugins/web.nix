{ pkgs, ... }:
{
  # TypeScript, JSON and CSS are built in: vtsls, eslint and the vscode
  # servers install through npm with the Node from editor.nix, and prettier
  # formats them all.
  programs.zed-editor = {
    extensions = [
      "html"
      "superhtml"
      "emmet"
      "vue"
    ];
    extraPackages = with pkgs; [
      superhtml
      emmet-language-server
      vue-language-server
    ];
    userSettings.languages.HTML = {
      # superhtml for diagnostics and formatting, as in Neovim.
      language_servers = [
        "superhtml"
        "emmet-language-server"
        "!vscode-html-language-server"
        "..."
      ];
      formatter.language_server.name = "superhtml";
    };
  };
}
