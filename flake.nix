{
  description = "A very basic flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
  };

  outputs = {
    self,
    nixpkgs,
  }: let
    pkgs = import nixpkgs {
      system = "x86_64-linux";
      config.allowUnfree = true;
    };
  in {
    allowUnfree = true;
    devShell = pkgs.mkShell {
      # Add any tools that we want in our dev-shell but aren't required to build
      # our application.
      nativeBuildInputs = with pkgs;
        [
          sops
          cargo
          clippy
          cmake
          nixpkgs-fmt
          rustc
          rustfmt
          cargo-edit
          (pkgs.callPackage ./package.nix {})
        ]
        # Merge our buildInputs into the devshell, so we have them when
        # using cargo tools from inside our devshell.
        ++ buildInputs
        ++ nativeBuildInputs;
      shellHook = ''

      '';
    };
    packages.x86_64-linux.docker-desktop = pkgs.callPackage ./package.nix {};

    packages.x86_64-linux.default = self.packages.x86_64-linux.docker-desktop;
  };
}
