{
  config,
  lib,
  unstable,
  pkgs-personal,
  ...
}:
let
  mod = config.mod.apps;
in
{
  config = lib.mkIf mod.enable {
    environment.systemPackages = with unstable; [
      ###############
      ## User apps ##
      ###############

      librewolf
      # google-chrome

      bitwarden-desktop

      rustdesk-flutter
      gnome-calculator
      baobab
      # gnome-disk-utility
      gparted
      mission-center
      # nvitop
      nvtopPackages.nvidia
      ncdu # wiztree
      # xarchiver ## Archive Manager
      kdePackages.ark # Archive Manager
      qutebrowser # For Webapps
      remmina
      netscanner
      dig

      ## Discord clients
      # vesktop
      # (discord.override {
      #   withOpenASAR = true;
      #   withVencord = true;
      # })
      equibop
      equicord
      ## Point equibop to custom equicord at /run/current-system/sw/bin/equicord-custom/
      ## Setting can be found in /EquiBop/DevoplerSettings/Equicord Location

      pkgs-personal.teamspeak
      # teamspeak6-client

      telegram-desktop

      sonobus

      ## Matrix Clients
      # nheko
      # cinny-desktop

      teams-for-linux

      waypipe
      xwayland-satellite

      ## KDE Dolphin
      ## kdePackages.dolphin
      # kdePackages.qtsvg
      # kdePackages.kio-fuse #to mount remote filesystems via FUSE
      # kdePackages.kio-extras #extra protocols support (sftp, fish and more)
      ### Previews Check Arch Wiki for this: https://wiki.archlinux.org/title/Dolphin#File_previews
      # kdePackages.kdegraphics-thumbnailers ## Pics, PDF, & Blender??
      # kdePackages.ffmpegthumbs ## videos
      # icoutils ## ico
      # kdePackages.kdesdk-thumbnailers ## Extentions
      # kdePackages.kimageformats ## Gimp
      # kdePackages.qtimageformats ## Other Pics
      # resvg ## Svgs
      # kdePackages.taglib ## Audio
      # (kdePackages.dolphin.overrideAttrs (oldAttrs: {
      # nativeBuildInputs = (oldAttrs.nativeBuildInputs or []) ++ [ makeWrapper ];
      # postInstall = (oldAttrs.postInstall or "") + ''
      #   wrapProgram $out/bin/dolphin \
      #       --set XDG_CONFIG_DIRS "${libsForQt5.kservice}/etc/xdg:$XDG_CONFIG_DIRS" \
      #       --run "${kdePackages.kservice}/bin/kbuildsycoca6 --noincremental ${libsForQt5.kservice}/etc/xdg/menus/applications.menu"
      # '';
      # }))

    ];

    ## For custom equicord overlay to copy to share
    environment.pathsToLink = [ "/share/equicord-custom" ];

    ## Run anything: https://github.com/nix-community/comma
    programs.nix-index-database.comma.enable = true;

    ##############
    ## FlatPaks ##
    ##############

    services.flatpak = {
      enable = true;
      update.onActivation = true;
      remotes = [
        {
          name = "flathub";
          location = "https://flathub.org/repo/flathub.flatpakrepo";
        }
      ];
      packages = [
        # "dev.vencord.Vesktop"
        "com.github.tchx84.Flatseal"
      ];
    };

    ############
    ## Thunar ## File Man
    ############

    # programs.thunar = {
    #   enable = true;
    #   plugins = with unstable; [
    #     thunar-archive-plugin
    #     thunar-volman # # Mounting Drives
    #     thunar-media-tags-plugin # # More Media Features
    #     thunar-vcs-plugin # # Git Intergration
    #   ];
    # };
    # services.tumbler.enable = true; # # Thunbnails
    # services.gvfs.enable = true; # # Mount, trash
    programs.xfconf.enable = true; # # Save Settings

    ################
    ## KdeConnect ## (Connect Phone)
    ################
    programs.kdeconnect = {
      enable = true;
    };
  };
}
