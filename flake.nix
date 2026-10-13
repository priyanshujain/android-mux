{
  description = "Share the clipboard with, or mirror, a connected Android device";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

  outputs = { self, nixpkgs }:
    let
      systems = [ "aarch64-darwin" "x86_64-darwin" ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAll (pkgs: {
        default = pkgs.rustPlatform.buildRustPackage {
          pname = "android-mux";
          version = (builtins.fromTOML (builtins.readFile ./Cargo.toml)).workspace.package.version;
          src = self;
          cargoLock.lockFile = ./Cargo.lock;
          doCheck = false;
          meta = {
            description = "Share the clipboard with, or mirror, a connected Android device";
            license = pkgs.lib.licenses.gpl3Plus;
            platforms = systems;
            mainProgram = "android-mux";
          };
        };
      });
    };
}
