{
  programs.opencode.settings.providers."strata" = {
    name = "Strata (local)";
    package = "@opencode/ai/providers/openai-compatible";
    settings = {
      baseURL = "http://127.0.0.1:8080/v1";
      modelsDiscovery = {
        enabled = true;
        smartModelName = true;
      };
    };
  };
}
