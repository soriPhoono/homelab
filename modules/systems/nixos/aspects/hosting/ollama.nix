/**
  Local LLM runtime: the nixpkgs Ollama service, serving open-weight models on
  127.0.0.1:11434 for the user's own tools (CodeCompanion in Neovim, the
  `ollama` CLI). Each device that can run models hosts its own; nothing is
  exposed to the tailnet. Models are pulled by hand (`ollama pull <model>`), not declared,
  since weights are state rather than configuration.

  The base aspect runs on the CPU. Include a sub-aspect to accelerate it:
  `rocm` for AMD discrete GPUs, `vulkan` for any other discrete GPU, or
  `vulkan.igpu` for an integrated Intel or AMD GPU.
*/
{ den, ... }:
{
  den.aspects.hosting.ollama = {
    nixos =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        onOwnFilesystem = import ./_private/on-own-filesystem.nix { inherit lib config; };
        # The unit runs with DynamicUser, so systemd keeps its StateDirectory
        # under /var/lib/private and links /var/lib/ollama to it.
        stateDirectory = "/var/lib/private/ollama";
      in
      {
        services.ollama = {
          enable = true;
          # Overridden by the accelerated sub-aspects.
          package = lib.mkDefault pkgs.ollama-cpu;
          environmentVariables = {
            # Single user: one resident model, unloaded after five idle
            # minutes so the GPU is free for everything else.
            OLLAMA_MAX_LOADED_MODELS = "1";
            OLLAMA_NUM_PARALLEL = "1";
            OLLAMA_KEEP_ALIVE = "5m";
            OLLAMA_FLASH_ATTENTION = "1";
            OLLAMA_KV_CACHE_TYPE = "q8_0";
          };
        };

        # Weights are large and slow to pull, so they survive the root reset.
        environment.persistence."/persist".directories = lib.optional (!onOwnFilesystem stateDirectory) {
          directory = stateDirectory;
          mode = "0700";
        };
        # impermanence creates missing parents 0755; systemd expects
        # /var/lib/private to be closed to other users.
        systemd.tmpfiles.rules = [ "d /var/lib/private 0700 root root -" ];

        environment.systemPackages = [ config.services.ollama.package ];
      };

    # AMD discrete GPUs through ROCm. gfx1100 (RX 7900 XTX) is supported
    # upstream, so no rocmOverrideGfx is needed. ROCm ignores Intel GPUs, so a
    # host's Intel iGPU stays out of it.
    rocm = {
      includes = [
        den.aspects.hosting.ollama
      ];

      nixos =
        { pkgs, ... }:
        {
          services.ollama = {
            package = pkgs.ollama-rocm;
            # Ollama truncates a prompt to half the context, so this is a
            # 64k-token prompt budget. Measured on gemma4:26b-a4b-it-qat: 5.6
            # GiB of the 24 GiB card stays free. The Q4_K_M build at 262144
            # starved the compositor, so keep this modest.
            environmentVariables.OLLAMA_CONTEXT_LENGTH = "131072";
          };
        };
    };

    # Any GPU with a Vulkan driver from Mesa. The package sets OLLAMA_VULKAN.
    vulkan = {
      includes = [
        den.aspects.hosting.ollama
      ];

      nixos =
        { pkgs, ... }:
        {
          services.ollama.package = pkgs.ollama-vulkan;
        };

      # Integrated GPUs share system memory, so Ollama skips them unless told
      # otherwise. With it set, the Arc iGPU on workstation-ares reported 23.2
      # GiB usable and a 32k default context; Ollama sizes the context from
      # that, so none is pinned here.
      igpu = {
        includes = [
          den.aspects.hosting.ollama.vulkan
        ];

        nixos = _: {
          services.ollama.environmentVariables.OLLAMA_IGPU_ENABLE = "1";
        };
      };
    };
  };
}
