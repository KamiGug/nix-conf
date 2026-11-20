{
  config,
  lib,
  pkgs,
  myLib,
  ...
}:
with lib; let
  cfg = config.apps.hammerspoon;
in {
  options.apps.hammerspoon = {
    enable = mkEnableOption "Hammerspoon + PaperWM configuration";

    paperWm = {
      enable =
        mkEnableOption "PaperWM tiling layer"
        // {default = true;};
    };

    audioMute = {
      enable =
        mkEnableOption "microphone mute hotkey (alt+cmd+m)"
        // {default = true;};

      device = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = "Name of the input device to mute; null follows the default input device";
      };
    };
  };

  config = mkIf cfg.enable (myLib.program.mk {
    dir = ./.;
    target = "hammerspoon";
    context = {
      prefixMods = "cmd,ctrl,alt,shift";
      terminal = config.apps.using.terminal;
      paperWm = {enabled = cfg.paperWm.enable;};
      audioMute = {
        enabled = cfg.audioMute.enable;
        device = cfg.audioMute.device;
      };
    };
    args = {inherit config lib pkgs myLib;};
  });
}
