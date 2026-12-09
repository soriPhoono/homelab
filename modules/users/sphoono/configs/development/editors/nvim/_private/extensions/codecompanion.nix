_: {
  programs.nvf.settings.vim = {
    # Chat and inline edits against the device's own Ollama
    # (hosting/ollama.nix). The built-in adapter already targets
    # localhost:11434 and defaults to a model that is pulled locally, so each
    # device uses whatever it holds; nothing leaves the machine.
    assistant.codecompanion-nvim = {
      enable = true;
      setupOpts = {
        interactions = {
          chat.adapter = "ollama";
          inline.adapter = "ollama";
        };
        display.action_palette.provider = "telescope";
      };
    };

    # <leader>a belongs to herdr (tools/herdr.nix).
    keymaps = [
      {
        mode = [
          "n"
          "v"
        ];
        key = "<leader>cc";
        action = "<cmd>CodeCompanionChat Toggle<CR>";
        desc = "Toggle chat";
      }
      {
        mode = [
          "n"
          "v"
        ];
        key = "<leader>ca";
        action = "<cmd>CodeCompanionActions<CR>";
        desc = "Action palette";
      }
      {
        mode = "v";
        key = "<leader>cs";
        action = "<cmd>CodeCompanionChat Add<CR>";
        desc = "Add selection to chat";
      }
      {
        mode = [
          "n"
          "v"
        ];
        key = "<leader>ci";
        action = ":CodeCompanion ";
        desc = "Inline prompt";
      }
    ];

    binds.whichKey.register."<leader>c" = "+CodeCompanion";
  };
}
