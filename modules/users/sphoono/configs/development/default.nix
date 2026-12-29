{ den, ... }: {
  den.aspects.sphoono.development.includes = [
    # Tools
    den.aspects.packages.honcho
    den.aspects.sphoono.development.editors.nvim
    den.aspects.sphoono.development.agents.opencode
    den.aspects.sphoono.development.tools.gh
  ];

  den.aspects.sphoono.development.desktop.includes = [
    den.aspects.sphoono.development.editors.obsidian
    den.aspects.sphoono.development.agents.opencode.desktop
    den.aspects.sphoono.development.editors.zed
  ];
}
