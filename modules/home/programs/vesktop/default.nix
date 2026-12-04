{ pkgs, lib, config, ... }:

with lib; let
  cfg = config.custom.home.programs.vesktop;
in
  {
    options.custom.home.programs.vesktop = {
      enable = mkEnableOption "vesktop discord client";
    };

    config = mkIf cfg.enable {
      home.packages = [
        pkgs.vesktop
      ];
      # let
      #   updated-vesktop = with pkgs.unstable; (pkgs.unstable.vesktop.overrideAttrs( finalAttrs: oldAttrs: {
      #     version = "1.7.2";
      #     src = fetchFromGitHub {
      #       owner = "Vencord";
      #       repo = "Vesktop";
      #       rev = "v1.7.2";
      #       hash = "sha256-BvUcoCNUj+O5Qs3V2V4hvZJI6RwcxfmwmPFNYNQXX4U=";
      #     };
      #     pnpmDeps = fetchPnpmDeps {
      #       inherit (finalAttrs)
      #         pname
      #         version
      #         src
      #         patches
      #       ;
      #       pnpm = pnpm_12;
      #       fetcherVersion = 5;
      #       hash = "sha256-sPc/crZsQM2CNmCiwnxWKLDNMk/Vnsaao97NrUnwdow=";
      #     };
      #   }));
      # in
      #   [
      #     updated-vesktop
      #   ];
    };
  }

