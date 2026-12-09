{ den, ... }: {
  den.aspects.sphoono.core = {
    includes = [
      den.aspects.sphoono.gpg
      den.aspects.sphoono.ssh

      den.aspects.sphoono.core.browser
      den.aspects.sphoono.core.google-chrome
      den.aspects.sphoono.core.communication
      den.aspects.sphoono.core.office
      den.aspects.sphoono.core.syncthing
      den.aspects.sphoono.core.compatibility
    ];

    homeManager = { pkgs, ... }: {
      home.packages = [ pkgs.wl-clipboard ];
      programs.jq.enable = true;
    };
  };
}
