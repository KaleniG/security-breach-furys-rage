# The same module for NixOS and Home Manager; they only differ in where packages go.
packagesPath:
{ config, lib, pkgs, ... }:

let
  cfg = config.programs.security-breach-furys-rage;
in
{
  options.programs.security-breach-furys-rage = {
    enable = lib.mkEnableOption "Security Breach: Fury's Rage (2021), with Wine. The game itself is added afterwards, with `security-breach-furys-rage install`";

    gameFolder = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "$HOME/Games/SecurityBreachFurysRage";
      description = "The folder the game and your progress are kept in. null means ~/.local/share/security-breach-furys-rage.";
    };

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ../package.nix { inherit (cfg) gameFolder; };
      defaultText = lib.literalExpression "pkgs.callPackage ./package.nix { inherit (config.programs.security-breach-furys-rage) gameFolder; }";
      description = "The package with the launcher, the app menu entry and the icon.";
    };
  };

  config = lib.mkIf cfg.enable (lib.setAttrByPath packagesPath [ cfg.package ]);
}
