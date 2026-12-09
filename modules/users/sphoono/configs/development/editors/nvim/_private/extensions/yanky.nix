let
  put = key: plug: desc: {
    inherit key desc;
    mode = [
      "n"
      "x"
    ];
    action = "<Plug>(${plug})";
  };
in
{
  programs.nvf.settings.vim = {
    # sqlite keeps the ring across sessions and shares it between running
    # instances; nvf's shada check rejects this config's options.
    utility.yanky-nvim = {
      enable = true;
      setupOpts.ring.storage = "sqlite";
    };

    keymaps = [
      (put "p" "YankyPutAfter" "Put after")
      (put "P" "YankyPutBefore" "Put before")
      (put "gp" "YankyGPutAfter" "Put after, cursor after")
      (put "gP" "YankyGPutBefore" "Put before, cursor after")
      # Right after a put, cycle what was put through the yank ring.
      {
        mode = "n";
        key = "<C-p>";
        action = "<Plug>(YankyPreviousEntry)";
        desc = "Previous yank";
      }
      {
        mode = "n";
        key = "<C-n>";
        action = "<Plug>(YankyNextEntry)";
        desc = "Next yank";
      }
      {
        mode = "n";
        key = "<leader>fy";
        action = "<cmd>YankyRingHistory<CR>";
        desc = "Yank history";
      }
    ];
  };
}
