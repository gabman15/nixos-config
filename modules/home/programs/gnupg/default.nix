{ pkgs, lib, config, ... }:

with lib; let
  cfg = config.custom.home.programs.gnupg;
in
  {
    options.custom.home.programs.gnupg = {
      enable = mkEnableOption "gnupg secret manager";
    };

    
    config = mkIf cfg.enable {
      programs.gpg.enable = true;
      services.gpg-agent = {
        enable = true;
        pinentry.package = with pkgs; pinentry-gnome3;
        enableSshSupport = true;
        defaultCacheTtl = 86400;
        maxCacheTtl = 86400;
      };
    };
  }
