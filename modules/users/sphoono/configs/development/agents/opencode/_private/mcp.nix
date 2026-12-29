{
  programs.opencode.settings.mcp.servers = {
    n8n = {
      type = "remote";
      url = "https://agents.cryptic-coders.net/mcp-server/http";
    };
    notion = {
      type = "remote";
      url = "https://mcp.notion.com/mcp";
    };
  };
}
