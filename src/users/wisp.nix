{
  # inputs,
  ...
}: {
  system = {
    config,
    pkgs,
    ...
  }: {
    programs.fish.enable = true;

    sops.secrets."user/wisp/password/password".neededForUsers = true;

    users.mutableUsers = false;

    users.users.wisp = {
      isNormalUser = true;
      description = "peon";
      home = "/home/wisp";
      shell = pkgs.fish;
      extraGroups = ["wheel" "networkmanager" "docker" "config-editor"];
      hashedPasswordFile = config.sops.secrets."user/wisp/password/password".path;
      # Keep the systemd user manager running without a graphical login so user
      # services (e.g. pueued) start on non-graphical hosts.
      linger = true;
    };
  };
  home = {
    pkgs,
    # config,
    # homeModules,
    ...
  }: {
    home.username = "wisp";
    home.homeDirectory = "/home/wisp";
    home.stateVersion = "24.05";

    programs.home-manager.enable = true;

    apps.lazygit.enable = true;
    apps.pueue.enable = true;
    apps.tmux = {
      enable = true;
      leader = "C-a";
    };
    apps.zsh.enable = true;
    apps.fish.enable = true;
    apps.git = {
      enable = true;
      hosts = {
        "github.com" = {
          name = "Kamil";
          email = "gug.kamil@gmail.com";
        };

        "git.ananas-project.dns-dynamic.net" = {
          name = "Nadir";
          email = "kg@ananas-project.dns-dynamic.net";
        };
      };
    };
    # apps.terminal.wezterm.enable = true;

    apps.ssh = {
      enable = true;
      privateKeys = {};
      hosts = {
        github = {
          host = "github.com";
          hostname = "github.com";
          user = "git";
          identityFile = "/home/peon/.ssh/github-priv-key";
        };
        # git-ananas = {
        #   host = "git.ananas-project.dns-dynamic.net";
        #   hostname = "git.ananas-project.dns-dynamic.net";
        #   user = "git";
        #   port = 22222;
        #   identityFile = "/home/peon/.ssh/ananas-priv-key";
        # };
      };
      sshfs.enable = true;
    };

    home.packages = with pkgs; [
      git
      git-lfs
      lazygit
    ];
  };
}
