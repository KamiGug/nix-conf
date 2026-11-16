{
  pkgs,
  lib,
}: {
  name ? "forgejo-runner",
  postfix ? "",
  domain ? null,
  protocol ? null,
  root ? "/mnt/nas",
  image ? "data.forgejo.org/forgejo/runner",
  tag ? "13",
  networks ? [],
  url ? "http://${forgejo}:3000",
  forgejo ? "forgejo${postfix}",
  runnerName ? null,
  labels ? ["docker:docker://data.forgejo.org/oci/node:lts"],
  capacity ? 1,
  timeout ? "3h",
  cachePort ? 8088,
  jobNetwork ? null,
  dockerHost ? "unix:///run/podman/podman.sock",
  podmanSocket ? "/run/podman/podman.sock",
  sopsFile ? null,
  templateVars ? {},
}: let
  mk = import ../mk.nix {inherit pkgs lib;};
  mkVolume = import ../mkVolume.nix;
  mkHealthcheck = import ../mkHealthcheck.nix;
  mkNetwork = import ../mkNetwork.nix;

  fullName = "${name}${postfix}";
  effectiveRunnerName =
    if runnerName != null
    then runnerName
    else fullName;
  effectiveJobNetwork =
    if jobNetwork != null
    then jobNetwork
    else if networks == []
    then ""
    else
      (mkNetwork {
        name = lib.head networks;
        inherit postfix;
      }).name;

  service = mk {
    inherit
      name
      postfix
      domain
      protocol
      root
      networks
      sopsFile
      ;
    dir = ../../../services/forgejo-runner;
    baseImage = "${image}:${tag}";
    configMount = "/etc/forgejo-runner";
    templateVars =
      templateVars
      // {
        inherit
          url
          capacity
          timeout
          cachePort
          dockerHost
          labels
          ;
        runner_name = effectiveRunnerName;
        container_network = effectiveJobNetwork;
      };
    environment = {
      FORGEJO_RUNNER_URL = url;
      FORGEJO_RUNNER_NAME = effectiveRunnerName;
    };
    volumes = [
      (mkVolume {
        hostPath = "${root}/${fullName}/data";
        containerPath = "/data";
        owner = "1000";
      })
      (mkVolume {
        hostPath = podmanSocket;
        containerPath = "/run/podman/podman.sock";
        create = false;
      })
      (mkVolume {
        hostPath = "/etc/localtime";
        containerPath = "/etc/localtime";
        readOnly = true;
        create = false;
      })
    ];
    containerUser = "0:0";
    dependsOn = [forgejo];
    healthcheck = mkHealthcheck {
      cmd = "forgejo-runner --version";
      interval = "30s";
      timeout = "5s";
      retries = 3;
      startPeriod = "10s";
    };
  };
in {
  inherit name fullName;
  inherit (service) module config compose networks ports image;
}
