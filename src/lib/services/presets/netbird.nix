{
  pkgs,
  lib,
}: {
  name ? "netbird",
  postfix ? "",
  domain ? "",
  protocol ? "http",
  root ? "/mnt/nas",
  image ? "docker.io/netbirdio/netbird-server",
  tag ? "0.79.0",
  dashboardImage ? "docker.io/netbirdio/dashboard",
  dashboardTag ? "v2.94.0",
  networks ? [],
  apiPort ? 8081,
  dashboardPort ? 8080,
  stunPort ? 3478,
  exposedAddress ? null,
  owner ? true,
  ownerUserSecret ? "services/${name}${postfix}/service/root_user",
  ownerPasswordSecret ? "services/${name}${postfix}/service/root_password",
  postgres ? {
    host = "postgres";
    port = 5432;
  },
  sopsFile ? null,
  templateVars ? {},
}: let
  mk = import ../mk.nix {inherit pkgs lib;};
  mkVolume = import ../mkVolume.nix;

  fullName = "${name}${postfix}";
  postgresHost = postgres.host or "postgres";
  postgresPort = postgres.port or 5432;
  effectiveExposedAddress =
    if exposedAddress != null
    then exposedAddress
    else "${protocol}://${fullName}.${domain}:${toString apiPort}";

  server = mk {
    inherit
      name
      postfix
      domain
      protocol
      root
      networks
      sopsFile
      ;
    dir = ../../../services/netbird;
    baseImage = "${image}:${tag}";
    configMount = "/etc/netbird";
    templateVars =
      templateVars
      // {
        inherit owner stunPort;
        exposedAddress = effectiveExposedAddress;
      };
    environment = {
      NETBIRD_DB_HOST = postgresHost;
      NETBIRD_DB_PORT = toString postgresPort;
    };
    secrets =
      {
        NB_AUTH_SECRET = {
          sopsName = "services/${fullName}/service/auth_secret";
          containerPath = "/run/secrets/NB_AUTH_SECRET";
          random = true;
        };
        NB_STORE_ENCRYPTION_KEY = {
          sopsName = "services/${fullName}/service/store_encryption_key";
          containerPath = "/run/secrets/NB_STORE_ENCRYPTION_KEY";
          random = true;
        };
        NETBIRD_DB_USER = {
          sopsName = "services/${fullName}/db/db_user";
          containerPath = "/run/secrets/NETBIRD_DB_USER";
        };
        NETBIRD_DB_PASSWORD = {
          sopsName = "services/${fullName}/db/db_password";
          containerPath = "/run/secrets/NETBIRD_DB_PASSWORD";
        };
        NETBIRD_DB_NAME = {
          sopsName = "services/${fullName}/db/db_table";
          containerPath = "/run/secrets/NETBIRD_DB_NAME";
        };
      }
      // lib.optionalAttrs owner {
        NETBIRD_OWNER_USER = {
          sopsName = ownerUserSecret;
          containerPath = "/run/secrets/NETBIRD_OWNER_USER";
        };
        NETBIRD_OWNER_PASSWORD = {
          sopsName = ownerPasswordSecret;
          containerPath = "/run/secrets/NETBIRD_OWNER_PASSWORD";
        };
      };
    volumes = [
      (mkVolume {
        hostPath = "${root}/${fullName}/data";
        containerPath = "/var/lib/netbird";
      })
      (mkVolume {
        hostPath = "/etc/localtime";
        containerPath = "/etc/localtime";
        readOnly = true;
        create = false;
      })
    ];
    ports = [
      "${toString apiPort}:80"
      "${toString stunPort}:${toString stunPort}/udp"
    ];
    dependsOn = [postgresHost];
  };

  dashboard = mk {
    name = "${name}-dashboard";
    inherit
      postfix
      domain
      protocol
      root
      networks
      sopsFile
      ;
    dir = ../../../services/netbird-dashboard;
    baseImage = "${dashboardImage}:${dashboardTag}";
    environment = {
      NETBIRD_MGMT_API_ENDPOINT = effectiveExposedAddress;
      NETBIRD_MGMT_GRPC_API_ENDPOINT = effectiveExposedAddress;
      AUTH_AUDIENCE = "netbird-dashboard";
      AUTH_CLIENT_ID = "netbird-dashboard";
      AUTH_CLIENT_SECRET = "";
      AUTH_AUTHORITY = "${effectiveExposedAddress}/oauth2";
      USE_AUTH0 = "false";
      AUTH_SUPPORTED_SCOPES = "openid profile email groups";
      AUTH_REDIRECT_URI = "/nb-auth";
      AUTH_SILENT_REDIRECT_URI = "/nb-silent-auth";
      NGINX_SSL_PORT = "443";
      LETSENCRYPT_DOMAIN = "none";
    };
    ports = ["${toString dashboardPort}:80"];
    dependsOn = [server.fullName];
  };
in {
  inherit name fullName;
  proxySnippet = [];
  module = {
    imports = [server.module dashboard.module];
  };
  config = server.config // dashboard.config;
  compose = server.compose;
  networks = lib.unique (server.networks ++ dashboard.networks);
  ports = server.ports ++ dashboard.ports;
  inherit (server) image;
}
