# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).
{
  pkgs,
  lib,
  myLib,
  ...
}: let
  domain = "lab.hm";
  root = "/var/lib/services";

  postgres = myLib.services.presets.postgres {
    inherit root;
    databases = {
      authentik = {};
      netbird = {};
    };
  };

  authentik = myLib.services.presets.authentik {
    inherit root domain;
    networks = ["proxy"];
    postgres.host = postgres.fullName;
  };

  netbird = myLib.services.presets.netbird {
    inherit root domain;
    networks = ["vpn"];
    postgres.host = postgres.fullName;
  };

  nginx = myLib.services.presets.nginx {
    inherit root domain;
    networks = ["proxy"];
    services = [authentik];
    tlsDir = "${root}/nginx/tls";
  };

  env = myLib.services.mkEnv {
    inherit domain root;
    services = [postgres authentik netbird nginx];
  };
in {
  imports = [
    ./hardware-configuration.nix
    env.module
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.initrd.luks.devices."luks-49d2d068-28eb-4625-8f0e-26bb8d4ad65c".device = "/dev/disk/by-uuid/49d2d068-28eb-4625-8f0e-26bb8d4ad65c";
  networking.hostName = "kkserv";
  networking.networkmanager.enable = true;

  my.sshd = {
    enable = true;
    authorizedKeys.wisp = ["ssh/public/hosts/kkserv"];
  };

  environment.systemPackages = with pkgs; [
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    #  wget
  ];

  networking.firewall.allowedTCPPorts = [53 80 443 8080 8081];
  networking.firewall.allowedUDPPorts = [53 3478];

  systemd.tmpfiles.rules = [
    "d ${root}/nginx/tls 0755 root root -"
  ];

  services.bind = {
    enable = true;
    checkConfig = false;
    directory = "/var/lib/bind";
    listenOn = ["any"];
    listenOnIpv6 = ["any"];
    cacheNetworks = [
      "[IP_ADDRESS]/8"
      "::1/128"
      "[IP_ADDRESS]/8"
      "[IP_ADDRESS]/12"
      "[IP_ADDRESS]/16"
    ];
    forwarders = ["[IP_ADDRESS]" "[IP_ADDRESS]"];
    extraConfig = ''
      include "/var/lib/bind/tsig.key";
    '';
    zones."lab.hm" = {
      master = true;
      file = "/var/lib/bind/db.lab.hm";
      allowQuery = ["any"];
      extraConfig = ''
        allow-update { key "kkserv"; };
      '';
    };
  };

  systemd.services.bind-dns-data = {
    description = "Install BIND zone data and TSIG key";
    wantedBy = ["multi-user.target"];
    before = ["bind.service"];
    requiredBy = ["bind.service"];
    after = ["sops-install-secrets.service"];
    wants = ["sops-install-secrets.service"];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      set -euo pipefail

      install -d -m 0770 -o bind -g bind /var/lib/bind

      host_ip="$(${pkgs.iproute2}/bin/ip -4 route get 8.8.8.8 | ${pkgs.gawk}/bin/awk '{for (i=1;i<=NF;i++) if ($i=="src") {print $(i+1); exit}}')"
      if [ -z "$host_ip" ]; then
        host_ip="1.1.1.1"
      fi

      cat >/var/lib/bind/db.lab.hm <<EOF
$TTL 300
@ IN SOA ns.lab.hm. hostmaster.lab.hm. (
  [PHONE]
  3600
  600
  604800
  300
)
  IN NS ns.lab.hm.
ns IN A $host_ip
@ IN A $host_ip
auth IN A $host_ip
vpn IN A $host_ip
nginx IN A $host_ip
git IN A $host_ip
file IN A $host_ip
wiki IN A $host_ip
EOF

      ${pkgs.bind}/bin/named-checkzone lab.hm /var/lib/bind/db.lab.hm >/dev/null
      chown bind:bind /var/lib/bind/db.lab.hm

      umask 077
      {
        printf 'key "kkserv" {\n'
        printf '  algorithm hmac-sha256;\n'
        printf '  secret "%s";\n' "$(cat /run/secrets/services/bind9/secret_key)"
        printf '};\n'
      } >/var/lib/bind/tsig.key
      chown bind:bind /var/lib/bind/tsig.key
    '';
  };
}