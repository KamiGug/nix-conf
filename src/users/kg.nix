{
  # inputs,
  ...
}: {
  system = {
    # config,
    pkgs,
    ...
  }: {
    programs.fish.enable = true;

    environment.shells = with pkgs; [
      fish
    ];

    users.users.kg = {
      # isNormalUser = true;
      description = "kg";
      home = "/Users/kg";
      shell = pkgs.fish;
      # extraGroups = ["wheel" "networkmanager" "docker" "config-editor"];
      # hashedPasswordFile = config.sops.secrets."users/kg/password_hash".path;
    };

    system.defaults.dock = {
      autohide = true;

      persistent-apps = [
        "/Users/kg/Applications/Home Manager Apps/Brave Browser.app"
        "/Users/kg/Applications/Home Manager Apps/Thunderbird.app"
        "/Users/kg/Applications/Home Manager Apps/WezTerm.app"
        "/System/Applications/App Store.app"
        "/Applications/Discord.app"
        "/Users/kg/Applications/Home Manager Apps/Spotify.app"
        "/Users/kg/Applications/Home Manager Apps/KeePassXC.app"
        "/Users/kg/Applications/Home Manager Apps/Zed.app"
        "/Users/kg/Applications/Home Manager Apps/PhpStorm.app"
      ];
    };
    # homebrew.brews = [ "docker" ];
    # "x2goclient"  "xquartz"
    homebrew.casks = [
      "tunnelblick"
      "discord"
      "virtualbox"
      "caffeine"
      "libreoffice"
    ];
  };
  home = {
    pkgs,
    # config,
    # homeModules,
    ...
  }: {
    home.username = "kg";
    home.homeDirectory = "/Users/kg";
    home.stateVersion = "24.05";

    programs.home-manager.enable = true;

    apps.zed.enable = true;
    apps.lazygit.enable = true;
    apps.pueue.enable = true;
    programs.tmux = {
      enable = true;
      clock24 = true;
      historyLimit = 100000;
      keyMode = "vi";
    };
    apps.fish = {
      enable = true;
    };

    apps.zsh = {
      enable = true;
    };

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
        "gitlab-p2.autobid.de" = {
          name = "Kamil Gugała";
          email = "k.gugala@contina.pl";
        };
      };
    };
    apps.terminal.wezterm.enable = true;
    apps.terminal.kitty = {
      enable = true;
      default = true;
    };

    apps.karabiner.enable = true;

    apps.opencode.enable = true;
    apps.tuicr.enable = true;

    # hammerspoon runs without PaperWM; OmniWM handles tiling
    apps.hammerspoon = {
      enable = true;
      paperWm.enable = true;
    };
    # apps.omniwm.enable = true;
    apps.ssh = {
      enable = true;
      privateKeys = {};
      hosts = {
        github = {
          host = "github.com";
          hostname = "github.com";
          user = "git";
          identityFile = "/Users/kg/.ssh/github-priv-key";
        };
        "gitlab-p2.autobid.de" = {
          host = "gitlab-p2.autobid.de";
          hostname = "gitlab-p2.autobid.de";
          user = "git";
          port = 10022;
          identityFile = "/Users/kg/.ssh/gitlab-contina";
        };
        # git-ananas = {
        #   host = "git.ananas-project.dns-dynamic.net";
        #   hostname = "git.ananas-project.dns-dynamic.net";
        #   user = "git";
        #   port = 22222;
        #   identityFile = "/Users/kg/.ssh/ananas-priv-key";
        # };
      };
      sshfs.enable = true;
    };
    home.packages = with pkgs; [
      # neovim
      # neovim-remote
      git
      git-lfs
      lazygit
      lazydocker
      brave
      thunderbird
      cloc

      spotify
      # discord
      openvpn

      keepassxc
      jetbrains.phpstorm

      docker
      colima

      bruno
      bruno-cli
      dbgate
    ];
    targets.darwin.copyApps.enable = true;
    targets.darwin.linkApps.enable = false;
  };
}
