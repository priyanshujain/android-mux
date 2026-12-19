{
  description = "Share the clipboard with, or mirror, a connected Android device";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

  outputs = { self, nixpkgs }:
    let
      systems = [ "aarch64-darwin" "x86_64-darwin" ];
      triples = { aarch64-darwin = "aarch64-apple-darwin"; };
      release = builtins.fromJSON (builtins.readFile ./nix/release.json);
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAll (pkgs:
        let
          meta = {
            description = "Share the clipboard with, or mirror, a connected Android device";
            license = pkgs.lib.licenses.gpl3Plus;
            platforms = systems;
            mainProgram = "android-mux";
          };
          triple = triples.${pkgs.stdenv.hostPlatform.system} or null;
          hash = if triple == null then null else release.hashes.${triple} or null;
          source = pkgs.rustPlatform.buildRustPackage {
            pname = "android-mux";
            version = (builtins.fromTOML (builtins.readFile ./Cargo.toml)).workspace.package.version;
            src = self;
            cargoLock.lockFile = ./Cargo.lock;
            doCheck = false;
            inherit meta;
          };
          released = pkgs.stdenvNoCC.mkDerivation {
            pname = "android-mux";
            inherit (release) version;
            src = pkgs.fetchurl {
              url = "https://github.com/priyanshujain/android-mux/releases/download/v${release.version}/android-mux-${release.version}-${triple}.tar.gz";
              inherit hash;
            };
            sourceRoot = ".";
            dontStrip = true;
            dontFixup = true;
            installPhase = ''
              install -Dm755 android-mux -t $out/bin
            '';
            inherit meta;
          };
        in
        {
          default = if hash != null then released else source;
          android-mux-source = source;
        });
    };
}
