{
  config,
  lib,
  myLib,
  ...
}: let
  cfg = config.apps.ripgrep;
in {
  options.apps.ripgrep.enable = lib.mkEnableOption "ripgrep config" // {default = true;};

  config = lib.mkIf cfg.enable (myLib.program.mk {
    dir = ./.;
    target = "ripgrep";
    args = {inherit config;};
  });
}
