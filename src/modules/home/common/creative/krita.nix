{
  config,
  pkgs,
  lib,
  ...
}:
with lib; let
  cfg = config.apps.krita;
in {
  options.apps.krita = {
    enable = mkEnableOption "Krita";
  };

  config = mkIf cfg.enable {
    home.packages = [pkgs.krita];
  };
}
