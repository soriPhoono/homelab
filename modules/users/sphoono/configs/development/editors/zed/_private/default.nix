{
  imports = [
    ./editor.nix
    ./keymaps.nix
    ./plugins/bash.nix
    ./plugins/clang.nix
    ./plugins/docker.nix
    ./plugins/fish.nix
    ./plugins/gdscript.nix
    ./plugins/go.nix
    ./plugins/just.nix
    ./plugins/kubernetes.nix
    ./plugins/lua.nix
    ./plugins/make.nix
    ./plugins/markdown.nix
    ./plugins/nix.nix
    ./plugins/python.nix
    ./plugins/qml.nix
    ./plugins/rust.nix
    ./plugins/sql.nix
    ./plugins/terraform.nix
    ./plugins/toml.nix
    ./plugins/web.nix
    ./plugins/xml.nix
    ./plugins/yaml.nix
    ./plugins/zig.nix
  ];

  # External agents come from the ACP registry, not the extension store.
  programs.zed-editor.userSettings.agent_servers = {
    claude-acp.type = "registry";
    opencode.type = "registry";
  };
}
