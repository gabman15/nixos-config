{ pkgs, lib, config, ... }:

with lib; let
  cfg = config.custom.home.programs.pass;
in
  {
    options.custom.home.programs.pass = {
      enable = mkEnableOption "password-store";
    };

    config = mkIf cfg.enable {
      programs.password-store = {
        enable = true;
        settings = { };
      };
    };
  }
