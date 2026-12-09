{ pkgs, ... }:
{
  programs.nvf.settings = {
    # octo drives the GitHub CLI; authenticate once with `gh auth login`.
    mnw.extraBinPath = [ pkgs.gh ];

    vim = {
      git.octo-nvim = {
        enable = true;
        # <leader>o is Obsidian and <leader>gh is diffview's file history.
        mappings = {
          issueList = "<leader>Gi";
          prList = "<leader>Gp";
          discussionList = "<leader>Gd";
          notificationList = "<leader>Gn";
          search = "<leader>Gs";
        };
      };

      binds.whichKey.register."<leader>G" = "+GitHub";
    };
  };
}
