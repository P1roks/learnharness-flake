{
  description = "LearnHarness — agent harness for learning, wrapped from upstream AppImage releases";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      packages = forAllSystems (
        system:
        rec {
          learnharness = nixpkgs.legacyPackages.${system}.callPackage ./package.nix { };
          default = learnharness;
        }
      );

      apps = forAllSystems (system: {
        default = {
          type = "app";
          program = "${self.packages.${system}.default}/bin/learnharness";
          meta.description = "Launch LearnHarness";
        };
      });
    };
}
