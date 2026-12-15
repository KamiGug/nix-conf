{
  config,
  lib,
  ...
}:
with lib; let
  cfg = config.my.tablet;
in {
  options.my.tablet = {
    enable = mkEnableOption "drawing tablet support";

    opentabletdriver = {
      enable = mkOption {
        type = types.bool;
        default = true;
        description = "Enable OpenTabletDriver for supported tablets.";
      };
    };
  };

  config = mkIf cfg.enable {
    hardware.opentabletdriver = {
      enable = cfg.opentabletdriver.enable;
      daemon.enable = cfg.opentabletdriver.enable;
    };

    hardware.uinput.enable = mkDefault cfg.opentabletdriver.enable;
  };
}
