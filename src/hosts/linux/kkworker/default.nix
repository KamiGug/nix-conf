{
  pkgs,
  myLib,
  ...
}: let
  domain = "lab.hm";
  root = "/mnt/nas";

  postgres = myLib.services.presets.postgres {
    inherit root;
    databases = {
      forgejo = {};
      wiki = {};
    };
  };
  forgejo = myLib.services.presets.forgejo {
    inherit root domain;
    networks = ["services"];
    postgres = {
      host = postgres.fullName;
    };
  };
  wiki = myLib.services.presets.wiki {
    inherit root domain;
    networks = ["services"];
    sitename = "KK Wiki";
    postgres = {
      host = postgres.fullName;
    };
  };
  forgejo-runner = myLib.services.presets.forgejo-runner {
    inherit root;
    networks = ["services"];
    forgejo = forgejo.fullName;
    runnerName = "kkworker";
  };
  env = myLib.services.mkEnv {
    inherit domain root;
    services = [postgres forgejo wiki forgejo-runner];
  };
in {
  imports = [
    ./hardware-configuration.nix
    env.module
  ];

  sopsSecrets.enable = true;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "kkworker";
  networking.networkmanager.enable = true;

  my.sshd = {
    enable = true;
    authorizedKeys.wisp = ["ssh/public/hosts/kkworker"];
  };

  environment.systemPackages = with pkgs; [
    vim
  ];
}
