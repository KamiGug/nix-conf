{pkgs, ...}: {
  home.packages = [pkgs.omniwm];

  launchd.agents.omniwm = {
    enable = true;
    config = {
      Program = "${pkgs.omniwm}/Applications/OmniWM.app/Contents/MacOS/OmniWM";
      RunAtLoad = true;
      KeepAlive = true;
      StandardOutPath = "/tmp/omniwm.log";
      StandardErrorPath = "/tmp/omniwm.err.log";
    };
  };
}
