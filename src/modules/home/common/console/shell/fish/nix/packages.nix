{pkgs, ...}: {
  home.packages = with pkgs; [
    direnv
    direnv-instant
  ];

  apps.my.scripts.enable = true;
}
