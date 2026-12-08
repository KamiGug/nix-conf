{
  config,
  lib,
  ...
}: let
  cfg = config.apps.pueue;
in {
  options.apps.pueue = {
    enable = lib.mkEnableOption "Pueue, a CLI process scheduler and manager";

    alias = lib.mkOption {
      type = lib.types.str;
      default = "defer";
      description = "Shell alias for adding a command to the pueue queue.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.pueue.enable = true;

    home.shellAliases.${cfg.alias} = "pueue add --";
  };
}
