{ inputs, ... }:
let
  overlay = final: _: {
    honcho-cli = final.python3Packages.buildPythonApplication {
      pname = "honcho-cli";
      version = (final.lib.importTOML "${inputs.honcho}/honcho-cli/pyproject.toml").project.version;
      pyproject = true;
      src = inputs.honcho;
      sourceRoot = "source/honcho-cli";
      build-system = [ final.python3Packages.hatchling ];
      dependencies = with final.python3Packages; [
        certifi
        click
        httpx
        questionary
        rich
        typer
        (buildPythonPackage {
          pname = "honcho-ai";
          version = (final.lib.importTOML "${inputs.honcho}/sdks/python/pyproject.toml").project.version;
          pyproject = true;
          src = "${inputs.honcho}/sdks/python";
          build-system = [
            setuptools
            wheel
          ];
          dependencies = [
            certifi
            httpx
            pydantic
          ];
          pythonImportsCheck = [ "honcho" ];
        })
      ];
      nativeCheckInputs = with final.python3Packages; [
        pytestCheckHook
        pytest-mock
      ];
      # Typer >= 0.26 vendors Click; use its Group in the command coverage test.
      postPatch = ''
        substituteInPlace tests/test_reads_create_nothing.py \
          --replace-fail 'isinstance(root, click.Group)' 'isinstance(root, typer.core.TyperGroup)'
      '';
      pythonImportsCheck = [ "honcho_cli.main" ];
      meta = {
        description = "Command-line client for Plastic Labs Honcho memory";
        homepage = "https://github.com/plastic-labs/honcho";
        license = final.lib.licenses.mit;
        mainProgram = "honcho";
      };
    };
  };
in
{
  den.aspects.packages.honcho = {
    nixos = { pkgs, ... }: {
      nixpkgs.overlays = [ overlay ];
      environment.systemPackages = [ pkgs.honcho-cli ];
    };
    homeManager = { pkgs, ... }: {
      nixpkgs.overlays = [ overlay ];
      home.packages = [ pkgs.honcho-cli ];
    };
  };
}
