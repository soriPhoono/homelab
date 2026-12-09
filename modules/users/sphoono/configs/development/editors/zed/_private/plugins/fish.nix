{
  programs.zed-editor = {
    # The extension ships only a grammar; fish_indent formats from stdin.
    extensions = [ "fish" ];
    userSettings.languages.Fish.formatter.external.command = "fish_indent";
  };
}
