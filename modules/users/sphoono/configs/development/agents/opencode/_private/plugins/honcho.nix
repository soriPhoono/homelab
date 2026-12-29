{
  sops.secrets."api/honcho-api-key" = { };
  programs.opencode.settings.plugin = [ "@honcho-ai/opencode-honcho" ];
}
