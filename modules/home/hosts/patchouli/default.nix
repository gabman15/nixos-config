{ config, pkgs, ... }:

{
  home.packages = with pkgs; [
    pulsemixer
    cifs-utils
    jetbrains.idea
    librewolf
    librecad
    libreoffice
    dbeaver-bin
    wireshark
  ];

  home.sessionVariables.TNS_ADMIN = "/home/${config.custom.opts.username}/.config/tnsnames";

  custom.themes.enable = true;
  custom.home.opts.stylix = true;
  custom.home.suites.fonts.enable = true;
  custom.home.suites.dev.enable = true;
  custom.home.suites.mpd.enable = true;
  custom.home.suites.mpd.mpd-host = "nitori.cow-monster.ts.net";
  custom.home.programs = {
    rmpc.badterm = true;
    gnupg.enable = true;
    sway.enable = true;
    sway.modifier = "Mod2";
    waybar.enable = true;
    kitty.enable = true;
    winclip.enable = true;
    vesktop.enable = true;
  };
  custom.home.opts.screens = {};
  home.stateVersion = "24.11";
}
