{
  config,
  lib,
  pkgs,
  myLib,
  ...
}:
with lib; let
  cfg = config.apps.omniwm;
in {
  options.apps.omniwm = {
    enable = mkEnableOption "OmniWM tiling window manager configuration";
  };

  config = mkIf cfg.enable (myLib.program.mk {
    dir = ./.;
    target = "omniwm";
    # OmniWM rewrites settings.toml from its GUI; force re-links the
    # declarative file over it on every switch.
    force = true;
    args = {inherit config lib pkgs myLib;};
  });
}
