{
  description = "NixOS flake for running an Ollama server (CPU, Vulkan, ROCm, and CUDA)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      supportedSystems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;

      mkServeApp = pkgs: pkg:
        let
          wrapper = pkgs.writeShellScriptBin "ollama-serve" ''
            exec "${pkg}/bin/ollama" serve "$@"
          '';
        in
        {
          type = "app";
          program = "${wrapper}/bin/ollama-serve";
        };
    in
    {
      packages = forAllSystems (system:
        let
          pkgs = import nixpkgs { inherit system; };
          pkgsUnfree = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };
        in
        {
          default = pkgs.ollama;
          ollama = pkgs.ollama;
          ollama-cpu = pkgs.ollama-cpu;
          ollama-vulkan = pkgs.ollama-vulkan;
          ollama-rocm = pkgs.ollama-rocm;
          ollama-cuda = pkgsUnfree.ollama-cuda;
        }
      );

      apps = forAllSystems (system:
        let
          pkgs = import nixpkgs { inherit system; };
          p = self.packages.${system};
        in
        {
          default = mkServeApp pkgs p.default;
          serve = mkServeApp pkgs p.default;
          serve-cpu = mkServeApp pkgs p.ollama-cpu;
          serve-vulkan = mkServeApp pkgs p.ollama-vulkan;
          serve-rocm = mkServeApp pkgs p.ollama-rocm;
          serve-cuda = mkServeApp pkgs p.ollama-cuda;
        }
      );

      nixosModules.default = { pkgs, lib, ... }: {
        services.ollama = {
          enable = lib.mkDefault true;
          package = lib.mkDefault pkgs.ollama;
          host = lib.mkDefault "127.0.0.1";
          port = lib.mkDefault 11434;
        };
      };

      devShells = forAllSystems (system:
        let
          pkgs = import nixpkgs { inherit system; };
        in
        {
          default = pkgs.mkShell {
            packages = [
              pkgs.ollama
              pkgs.nixfmt-rfc-style
            ];
          };
        }
      );
    };
}
