{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.apps.tuicr;
in {
  options.apps.tuicr = {
    enable = lib.mkEnableOption "tuicr, a TUI for reviewing git/jj/hg diffs";
  };

  config = lib.mkIf cfg.enable {
    home.packages = [pkgs.tuicr];

    # Enable live refresh so tuicr notices diff/file changes while open.
    xdg.configFile."tuicr/config.toml".text = ''
      diff_watch_interval_ms = 1000
      review_watch_interval_ms = 1000
    '';
  };
}
