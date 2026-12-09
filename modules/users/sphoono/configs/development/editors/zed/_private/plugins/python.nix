{ pkgs, ... }:
{
  programs.zed-editor = {
    extraPackages = with pkgs; [
      pyright
      ruff
    ];
    # pyright for types, the ruff server for lint diagnostics and code actions,
    # as in Neovim. Format matches templates#python: ruff check (extend-select
    # I) then ruff format.
    userSettings.languages.Python = {
      language_servers = [
        "pyright"
        "ruff"
        "!basedpyright"
        "..."
      ];
      code_actions_on_format = {
        "source.fixAll.ruff" = true;
        "source.organizeImports.ruff" = true;
      };
      formatter.language_server.name = "ruff";
    };
  };
}
