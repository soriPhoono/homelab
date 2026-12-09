{
  # Space-leader binds that mirror the Neovim ones (telescope, LSP, trouble,
  # neo-tree, neogit, codecompanion), so both editors share muscle memory.
  programs.zed-editor.userKeymaps = [
    {
      context = "VimControl && !menu";
      bindings = {
        # Find (telescope)
        "space f f" = "file_finder::Toggle";
        "space f g" = "pane::DeploySearch";
        "space f b" = "tab_switcher::Toggle";
        "space f l s" = "outline::Toggle";

        # LSP
        "space l f" = "editor::Format";
        "space l a" = "editor::ToggleCodeActions";
        "space l n" = "editor::Rename";
        "space l H" = "editor::Hover";
        "space l D" = "editor::GoToDefinition";
        "space l i" = "editor::GoToImplementation";
        "space l t" = "editor::GoToTypeDefinition";
        "space l r" = "editor::FindAllReferences";
        "space l W" = "project_symbols::Toggle";

        # Lists (trouble)
        "space x x" = "diagnostics::Deploy";

        # Panels
        "space e" = "project_panel::ToggleFocus";
        "space g s" = "git_panel::ToggleFocus";
        "space g d" = "git::Diff";
        "space g b" = "git::Blame";
        "space c c" = "agent::ToggleFocus";
        "space c i" = "assistant::InlineAssist";
        "ctrl-t" = "terminal_panel::Toggle";
      };
    }
    {
      context = "vim_mode == visual && !menu";
      bindings."space c s" = "agent::AddSelectionToThread";
    }
    {
      # The file finder and search also work with no file open.
      context = "EmptyPane || SharedScreen";
      bindings = {
        "space f f" = "file_finder::Toggle";
        "space f g" = "pane::DeploySearch";
        "space e" = "project_panel::ToggleFocus";
      };
    }
  ];
}
