{ inputs, config, ... }:

{
  custom = {
    themes.enable = true;
    nixos = {
      suites = {
        wsl.enable = true;
#        work-mounts.enable = true;
      };
      programs = {
        tailscale.enable = true;
        squid.enable = true;
        docker.enable = true;
        wireshark.enable = true;
        qemu.enable = true;
      };
      behavior.locale.enable = true;
    };
  };

  programs.nix-ld.enable = true;

  virtualisation.docker.daemon.settings = {
    "default-address-pools" = [
      {
        "base" = "192.168.0.1/16";
        "size" = 24;
      }
    ];
  };

  networking = import ../../../../secrets/git-crypt/work-dns.nix;
  services.squid.extraConfig = "include /secrets/squid-work-conf";
  services.squid.validateConfig = false;

  system.stateVersion = "24.11";
}
