{
  description = "Security Breach: Fury's Rage (2021), on today's Linux";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAll (pkgs: rec {
        security-breach-furys-rage = pkgs.callPackage ./package.nix { };
        default = security-breach-furys-rage;
      });

      overlays.default = final: _prev: {
        security-breach-furys-rage = final.callPackage ./package.nix { };
      };

      # programs.security-breach-furys-rage.enable = true;
      nixosModules.default = import ./nix/module.nix [ "environment" "systemPackages" ];
      homeManagerModules.default = import ./nix/module.nix [ "home" "packages" ];

      checks = forAll (pkgs: {
        build = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
        shellcheck = pkgs.runCommand "shellcheck" { } ''
          ${pkgs.shellcheck}/bin/shellcheck ${./security-breach-furys-rage} ${./make-zip}
          touch $out
        '';
      });
    };
}
