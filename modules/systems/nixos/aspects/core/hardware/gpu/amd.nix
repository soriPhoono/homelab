{ den, ... }: {
  den.aspects.core.hardware.gpu.amd = {
    nixos = { pkgs, ... }: {
      imports = [
        ./_private
      ];
      environment.systemPackages = with pkgs; [
        nvtopPackages.full
      ];
    };
    gpgpu = {
      includes = [
        den.aspects.core.hardware.gpu.amd
      ];
      nixos = { pkgs, ... }: {
        hardware.amdgpu = {
          opencl.enable = true;
          zluda.enable = true;
          zluda.package = pkgs.zluda.overrideAttrs (old: {
            patches = (old.patches or [ ]) ++ [ ./_private/zluda-cargo-profile.patch ];
          });
        };
        systemd.tmpfiles.rules = [
          "L+ /opt/rocm/hip - - - - ${pkgs.rocmPackages.clr}"
        ];
      };
    };
  };
}
