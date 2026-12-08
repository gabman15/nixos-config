{ inputs, pkgs, lib, config, ... }:

with lib; let
  cfg = config.custom.home.programs.backgrounder;
  backgrounder-config = "/secrets/backgrounder-config";
in
  {
    options.custom.home.programs.backgrounder = {
      enable = mkEnableOption "backgrounder script";
    };

    config = mkIf cfg.enable {
      home.packages = [
        (pkgs.writeShellScriptBin "backgrounder" ''
        ${inputs.gabe-backgrounder.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/gabe-backgrounder -c ${backgrounder-config}
        '')
      ];
      systemd.user.timers.backgrounder = {
        Install = {
          WantedBy = [ "timers.target" ];
        };
        Timer = {
          OnCalendar = "*-*-* *:0,15,30,45:00";
          Unit = "backgrounder.service";
        };
      };
      systemd.user.services.backgrounder = {
        Service = {
          ExecStart = ''
            ${inputs.gabe-backgrounder.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/gabe-backgrounder -c ${backgrounder-config}
          '';
        };
      };
    };
  }
