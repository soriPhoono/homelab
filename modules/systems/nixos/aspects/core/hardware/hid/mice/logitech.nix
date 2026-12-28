{
  den.aspects.core.hardware.hid.mice.logitech.nixos = _: {
    nixpkgs.overlays = [
      (_final: prev: {
        python314Packages = prev.python314Packages.overrideScope (
          _pyFinal: pyPrev: {
            # hid-parser 0.1.0 requires flit_core >=3.2,<4 while nixpkgs now
            # ships flit-core 4.2.0; use the pinned compatible flit-core_3.
            hid-parser = pyPrev.hid-parser.override {
              flit-core = pyPrev.flit-core_3;
            };
          }
        );
      })
    ];

    programs.solaar = {
      enable = true;
      userService.enable = true;
    };
  };
}
