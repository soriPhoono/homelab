{
  sops.secrets."api/9router-api-key" = { };
  programs.opencode.settings.providers."9router" = {
    name = "9router";
    package = "@opencode/ai/providers/openai-compatible";
    settings = {
      baseURL = "https://sphoono-vps-9router.xerus-augmented.ts.net/v1";
      apiKey = "{env:NINEROUTER_API_KEY}";
      modelsDiscovery = {
        enabled = true;
        smartModelName = true;
        modelInfoFormat = "9router";
      };
    };
  };
}
