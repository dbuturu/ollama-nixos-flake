# Ollama Server NixOS Flake

A Nix flake for running a local [Ollama](https://ollama.com/) server on NixOS (`x86_64-linux` and `aarch64-linux`), with outputs for CPU, Vulkan, ROCm, and CUDA backends.

## Quick Start

Start the Ollama server (`127.0.0.1:11434`) in one command:

```bash
# Default (CPU)
nix run .

# Or pick a GPU backend:
nix run .#serve-vulkan   # Universal Linux GPU (AMD / Intel / NVIDIA)
nix run .#serve-rocm     # AMD ROCm
nix run .#serve-cuda     # NVIDIA CUDA
```

In a second terminal, pull a model (for example, to use with DWSIM Assistant):

```bash
nix run .#ollama -- pull llama3.2:3b
```

## Add to Your NixOS Configuration (Systemd Service)

To run Ollama automatically in the background as a systemd service:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    ollama-flake.url = "github:<your-username>/<your-repo>";
  };

  outputs = { nixpkgs, ollama-flake, ... }: {
    nixosConfigurations.<hostname> = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ollama-flake.nixosModules.default
        ({ pkgs, ... }: {
          services.ollama = {
            enable = true;
            # Choose one: pkgs.ollama-cpu, pkgs.ollama-vulkan, pkgs.ollama-rocm, pkgs.ollama-cuda
            package = pkgs.ollama-vulkan;
            loadModels = [ "llama3.2:3b" ];
          };
        })
      ];
    };
  };
}
```

## Licensing

- **This repository** (`flake.nix`): Licensed under the [MIT License](LICENSE).
- **Ollama** (`ollama`, `ollama-cpu`, `ollama-vulkan`, `ollama-rocm`): Licensed under the **MIT License**, requiring no unfree allowance.
- **CUDA backend** (`ollama-cuda`): NVIDIA's CUDA libraries are **unfree**, so `ollama-cuda` in `flake.nix` explicitly sets `config.allowUnfree = true` for that output only.
