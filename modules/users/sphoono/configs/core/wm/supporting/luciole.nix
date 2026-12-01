# Luciole: Noctalia's native Wayland file manager, the desktop counterpart to
# yazi. It opens directories, answers "show in folder" requests from other
# applications, and uses GVfs for Trash and network locations.
{
  den,
  inputs,
  ...
}:
{
  # Pre-built from noctalia's binary cache. Hits need luciole's own pinned
  # nixpkgs, so the input deliberately does not follow ours, and the `cachix`
  # branch always points at the latest commit CI has cached.
  flake-file.inputs.luciole = {
    url = "github:noctalia-dev/luciole/cachix";
    # Keeps flake-file's auto-follow from adding `nixpkgs.follows` back.
    inputs.nixpkgs.autoFollow = false;
  };
  flake-file.nixConfig = {
    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

  den.aspects.sphoono.core.wm.supporting.luciole = {
    includes = [ den.aspects.desktop.components.gnome.gvfs ];

    homeManager =
      { config, ... }:
      let
        package = config.programs.luciole.package;
      in
      {
        imports = [ inputs.luciole.homeModules.default ];

        programs.luciole.enable = true;

        xdg.mimeApps.defaultApplications."inode/directory" = [ "dev.noctalia.luciole.desktop" ];

        # Installing the package exposes its org.freedesktop.FileManager1
        # service, but another provider could win. A copy under the user's own
        # data directory takes precedence, as upstream's PACKAGING.md advises.
        xdg.dataFile."dbus-1/services/org.freedesktop.FileManager1.service".source =
          "${package}/share/dbus-1/services/dev.noctalia.luciole.FileManager1.service";
      };
  };
}
