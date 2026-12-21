{ den, ... }: {
  den.aspects.spookyskelly.core = {
    includes = [
      den.aspects.spookyskelly.core.browser
      den.aspects.spookyskelly.core.communication
      den.aspects.spookyskelly.core.google-chrome
      den.aspects.spookyskelly.core.office
      den.aspects.spookyskelly.core.compatibility
    ];

    homeManager = _: {
      programs.jq.enable = true;
    };
  };
}
