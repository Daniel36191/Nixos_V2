{
  pkgs,
  config,
  var,
  ...
}:
{
  ## Cpu
  services.auto-cpufreq = {
    enable = !config.programs.dms-shell.enable;
    settings = {
      battery = {
        governor = "powersave";
        turbo = "never";
      };
      charger = {
        governor = "performance";
        turbo = "auto";
      };
    };
  };

  ## Steam Frame
  ## Enable 6gh band
  boot.extraModprobeConfig = ''
    options cfg80211 ieee80211_regdom=NA
  '';
  environment.systemPackages = with pkgs; [ iw ];

  services.hardware.openrgb = {
    enable = true;
    package = pkgs.openrgb-with-all-plugins;
    motherboard = "amd";
  };

  hardware = {
    openrazer = {
      enable = true;
      users = [ var.username ];
    };
    block = {
      defaultScheduler = "mq-deadline";
      defaultSchedulerRotational = "bfq";
    };
  };

  fileSystems = {
    "/home".options = [ "noatime" ];

    "/media/fat" = {
      device = "/dev/disk/by-uuid/01DA383CA1F608A0";
      fsType = "ntfs";
      options = [
        "defaults"
        "uid=1000"
        "gid=1000"
        "rw"
        "exec"
        "umask=000"
        "nofail"
      ];
    };

    "/media/archive" = {
      device = "/dev/disk/by-uuid/627038dc-7b4a-4469-8281-decae3b3cac4";
      fsType = "ext4";
      options = [
        "rw"
        "defaults"
        "nofail"
      ];
    };
  };
}
