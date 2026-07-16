# References:
# * https://github.com/Misterio77/nix-starter-configs
# * https://gitlab.com/drishal/dotfiles
# * https://github.com/pdg137/pi5-nixos-setup
# * https://github.com/nvmd/nixos-raspberrypi-demo

{
  description = ''
    Examples of NixOS systems' configuration for Raspberry Pi boards
    using nixos-raspberrypi
  '';

  nixConfig = {
    # bash-prompt = "\[nixos-raspberrypi-demo\] ➜ ";
    extra-substituters = [
      "https://nix-community.cachix.org"
      "https://nixos-raspberrypi.cachix.org"
    ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "nixos-raspberrypi.cachix.org-1:4iMO9LXa8BqhU+Rpg6LQKiGa2lsNh/j2oiYLNOQ5sPI="
    ];
    connect-timeout = 5;
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixos-raspberrypi.url = "github:nvmd/nixos-raspberrypi/main";
  };

  outputs = { self, nixpkgs, nixos-raspberrypi, ... }@inputs:
    let
      allSystems = nixpkgs.lib.systems.flakeExposed;
      forSystems = systems: f: nixpkgs.lib.genAttrs systems (system: f system);
    in
    {

      devShells = forSystems allSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell {
            nativeBuildInputs = with pkgs; [
              nil # lsp language server for nix
              nixpkgs-fmt
              nix-output-monitor
              nixos-anywhere.packages.${system}.default
            ];
          };
        }
      );

      nixosConfigurations =
        {
          kiwi = nixos-raspberrypi.lib.nixosSystemFull {
            specialArgs = inputs;
            modules = [
              (
                {
                  config,
                  pkgs,
                  lib,
                  nixos-raspberrypi,
                  ...
                }:
                {
                  imports = with nixos-raspberrypi.nixosModules; [
                    raspberry-pi-5.base
                    raspberry-pi-5.page-size-16k
                    ./nix/hosts/kiwi/pi5-configtxt.nix
                    ./nix/hosts/common/configuration.nix
                    ./nix/hosts/kiwi/configuration.nix
                  ];
                }
              )
            ];
          };
        };
    };
}
