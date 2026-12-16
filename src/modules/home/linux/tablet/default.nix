{
  config,
  lib,
  osConfig ? null,
  ...
}: let
  osTablet = osConfig.my.tablet or {};
  enable =
    (osConfig != null)
    && (osTablet.enable or false)
    && ((osTablet.opentabletdriver.enable or false));
in {
  config = lib.mkIf enable {
    home.activation.installOpenTabletDriverSettings =
      lib.hm.dag.entryAfter ["writeBoundary"] ''
        mkdir -p "$HOME/.config/OpenTabletDriver"
        install -m 0644 ${./settings.json} "$HOME/.config/OpenTabletDriver/settings.json"
      '';
  };
}
