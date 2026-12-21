{
  den.aspects.core.swap.zram.nixos =
    { lib, ... }:
    {
      zramSwap = {
        enable = true;
        algorithm = "zstd";
        priority = 5;
      };

      # Swapping to zram is cheap compared with dropping page cache, so swap
      # eagerly, one page at a time, and wake kswapd earlier. These are the
      # values Pop!_OS and the Arch wiki use for zram.
      boot.kernel.sysctl = lib.mapAttrs (_: lib.mkDefault) {
        "vm.swappiness" = 180;
        "vm.page-cluster" = 0;
        "vm.watermark_boost_factor" = 0;
        "vm.watermark_scale_factor" = 125;
      };
    };
}
