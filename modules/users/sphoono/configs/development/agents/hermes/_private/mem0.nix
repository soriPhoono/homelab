# Mem0 as Hermes' external memory provider (Platform mode), next to the
# built-in MEMORY.md and USER.md. It shares Claude Code's Mem0 identity
# (user_id = the login name, as Claude Code's plugin uses $USER), so Hermes
# recalls what coding sessions stored. The sharing is one-way: Hermes writes
# carry no app_id, and Claude Code always filters by one.
{ inputs }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  src = inputs.mem0;
  plugin = "${src}/integrations/hermes-plugin-mem0";

  # The sealed venv the module builds: the base package with the same
  # dependency groups, but without extraPythonPackages, which this module
  # defines from it.
  cfg = config.services.hermes-agent;
  hermes = cfg.package.override (prev: {
    extraDependencyGroups = (prev.extraDependencyGroups or [ ]) ++ cfg.extraDependencyGroups;
  });
  inherit (hermes.passthru) python hermesVenv;
  inherit (python) sitePackages;

  mem0ai = python.pkgs.buildPythonPackage {
    pname = "mem0ai";
    inherit ((lib.importTOML "${src}/pyproject.toml").project) version;
    pyproject = true;
    inherit src;
    build-system = [ python.pkgs.hatchling ];
    # `import mem0` loads the OSS Memory class too, so Platform mode still
    # needs the vector-store and telemetry libraries at import time.
    dependencies = with python.pkgs; [
      httpx
      openai
      posthog
      protobuf
      pydantic
      pytz
      qdrant-client
      sqlalchemy
    ];
    pythonRelaxDeps = true;
    dontCheckRuntimeDeps = true;
    doCheck = false;
  };

  # The module refuses any extra Python package, transitive ones included,
  # that the sealed venv already ships (pydantic, httpx, openai, protobuf…).
  # Bundle mem0ai's closure into one module without the packages the venv
  # has, so it imports against the venv's copies instead.
  mem0Python = python.pkgs.toPythonModule (
    pkgs.runCommand "hermes-mem0-python"
      {
        pname = "hermes-mem0-python";
        inherit (mem0ai) version;
      }
      ''
        ${python}/bin/python3 - ${hermesVenv}/${sitePackages} $out/${sitePackages} ${
          toString (python.pkgs.requiredPythonModules [ mem0ai ])
        } <<'PY'
        import pathlib, re, sys

        def names(site):
            found = set()
            for info in pathlib.Path(site).glob("*.dist-info"):
                for line in (info / "METADATA").read_text(errors="replace").splitlines():
                    if line.startswith("Name:"):
                        found.add(re.sub(r"[-_.]+", "-", line.split(":", 1)[1].strip()).lower())
                        break
            return found

        core, out, packages = names(sys.argv[1]), pathlib.Path(sys.argv[2]), sys.argv[3:]
        out.mkdir(parents=True)
        for package in packages:
            site = pathlib.Path(package) / "${sitePackages}"
            provided = names(site) if site.is_dir() else set()
            if not provided or provided & core:
                continue
            for entry in site.iterdir():
                target = out / entry.name
                if entry.name != "__pycache__" and not target.exists():
                    target.symlink_to(entry)
        PY
      ''
  );
in
{
  sops = {
    secrets."api/mem0-api-key" = { };
    # Read at every Hermes start by the command secret source below, so the
    # key never enters ~/.hermes/.env, and a boot-time activation that runs
    # before sops-nix has decrypted cannot leave it out.
    templates."hermes-secrets.env".content = ''
      MEM0_API_KEY=${config.sops.placeholder."api/mem0-api-key"}
    '';
  };

  services.hermes-agent = {
    extraPythonPackages = [ mem0Python ];

    # The provider name is the directory name under plugins/, so install
    # the files there rather than through extraPlugins (nix-managed-<name>).
    hermesHomeFiles =
      # The contents, not the path: a string value is written as the file's
      # contents (only a path or a top-level store path is installed as a
      # file, and these are files inside the input's source).
      lib.mapAttrs'
        (name: _: lib.nameValuePair "plugins/mem0/${name}" (builtins.readFile "${plugin}/${name}"))
        (
          lib.filterAttrs (
            name: type: type == "regular" && (lib.hasSuffix ".py" name || name == "plugin.yaml")
          ) (builtins.readDir plugin)
        )
      // {
        "mem0.json" = builtins.toJSON {
          mode = "platform";
          user_id = config.home.username;
          agent_id = "hermes";
        };
      };

    environment.MEM0_TELEMETRY = "false";

    settings = {
      memory.provider = "mem0";
      secrets.command = {
        enabled = true;
        command = "${lib.getExe' pkgs.coreutils "cat"} ${
          lib.escapeShellArg config.sops.templates."hermes-secrets.env".path
        }";
      };
    };
  };
}
