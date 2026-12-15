{
  description = "Home Manager module for LazyVim";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    nvim-treesitter = {
      flake = false;
      url = "github:nvim-treesitter/nvim-treesitter/main";
    };

    nvim-treesitter-textobjects = {
      flake = false;
      url = "github:nvim-treesitter/nvim-treesitter-textobjects/main";
    };

    systems.url = "github:nix-systems/default-linux";
    tailwindcss-colorizer-cmp-nvim.url = "github:roobert/tailwindcss-colorizer-cmp.nvim";
    tailwindcss-colorizer-cmp-nvim.flake = false;

    blink-compat.url = "github:saghen/blink.compat";
    blink-compat.flake = false;
  };

  outputs =
    {
      nixpkgs,
      self,
      systems,
      ...
    }:
    let
      eachSystem = nixpkgs.lib.genAttrs (import systems);
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
    in
    {
      apps = eachSystem (system: import ./apps self system);

      nativeBuildInputs = with pkgs; [
        clang
        tree-sitter
      ];

      homeManagerModules = {
        default = self.homeManagerModules.lazyvim;
        lazyvim = import ./lazyvim self;
      };

      lib = import ./lib { inherit (nixpkgs) lib; };

      overlays = import ./overlays self;

      packages = eachSystem (
        system:
        let
          inherit (import nixpkgs { inherit system; })
            callPackage
            lib
            neovim-unwrapped
            wrapNeovimUnstable
            ;

          wrapNeovim = neovim-unwrapped: lib.makeOverridable (wrapNeovimUnstable neovim-unwrapped);
        in
        {
          inherit wrapNeovim;

          astro-ts-plugin = callPackage ./pkgs/astro-ts-plugin { };
          markdown-toc = callPackage ./pkgs/markdown-toc { };
          neovim = wrapNeovim neovim-unwrapped {
            autowrapRuntimeDeps = false;
            withPython3 = false;
            waylandSupport = false;
            withRuby = false;
            wrapRc = false;
          };
          typescript-svelte-plugin = callPackage ./pkgs/typescript-svelte-plugin { };
        }
      );
    };
}
