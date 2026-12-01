{
  config,
  inputs,
  pkgs,
  ...
}:

{

  imports = [
    inputs.zen-browser.homeModules.twilight
    inputs.dms.homeModules.dank-material-shell
    inputs.dms-plugin-registry.homeModules.default
    inputs.dcal.homeModules.default
    inputs.dfiles.homeModules.default
  ];

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "application/pdf" = "org.pwmt.zathura.desktop";
    };
  };

  programs.dank-material-shell = {

    enable = true;

    settings = {
      currentThemeName = "dynamic";
      currentThemeCategory = "dynamic";
      iconThemeDark = "Papirus";
      iconThemeLight = "Papirus";
      matugenSpec = "dms";
      matugenScheme = "scheme-tonal-spot";
      blurWallpaperOnOverview = true;
      wallpaperFillMode = "Fill";
      lowerDisplayRefreshRateOnBattery = true;
      batteryProfileName = "0";
      acProfileName = "2";
      enableFprint = true;
      barConfigs = [
        {
          id = "default";
          name = "Main Bar";
          enabled = true;
          island = true;
          islandNotch = true;
          islandHomeLayout = [
            {
              id = "workspaces";
              enabled = true;
            }
            {
              id = "keyboardLayout";
              enabled = true;
            }
          ];
          position = 0;
          widgetPadding = 8;
          leftWidgets = [
            # "launcherButton"
            # "dankPomodoroTimer"
            # "workspaceSwitcher"
            {
              id = "network_speed_monitor";
              compactMode = true;
            }
            "focusedWindow"
          ];
          centerWidgets = [
            "dankKDEConnect"
            # "music"
            "clock"
            "weather"
            # "keyboard_layout_name"
          ];
          rightWidgets = [
            "dankscale"
            "dankKDEConnect"
            "systemTray"
            "clipboard"
            "cpuUsage"
            "memUsage"
            "notificationButton"
            "battery"
            "controlCenterButton"
          ];
        }
      ];

      dockConfigs = [
        {
          id = "dock";
          name = "Dock";
          enabled = true;
          position = 1;
          autoHide = true;
          launcherLogoMode = "apps";
          showTrash = true;
        }
      ];
    };

    session = {
      wallpaperPath = "${config.home.homeDirectory}/Pictures/wallpapers/current/future-1.webp";
      wallpaperCyclingEnabled = true;
      wallpaperCyclingFolderPath = "${config.home.homeDirectory}/Pictures/wallpapers/current";
      wallpaperCyclingRecursive = true;
      wallpaperCyclingRandom = true;
      wallpaperCyclingMode = "interval";
      wallpaperCyclingInterval = 300;
      weatherLocation = "Pilsen, CZ";
      weatherCoordinates = "49.7475,13.3776";
      dockPins = {
        dock = [
          "zen-twilight"
          "dev.duxlabs.files"
          "heroic"
          "org.prismlauncher.PrismLauncher"
        ];
      };
    };

    plugins = {
      dankPomodoroTimer.enable = true;
      dankKDEConnect.enable = true;
      dankStickerSearch.enable = true;
      dankGifSearch.enable = true;
      dankscale.enable = true;
    };

    #quickshell.package = inputs.quickshell.packages.${pkgs.stdenv.hostPlatform.system}.quickshell;
    quickshell.package = pkgs.quickshell;

    systemd = {
      enable = true;
      restartIfChanged = true;
    };

    enableSystemMonitoring = true;
    enableVPN = true;
    enableDynamicTheming = true;
    enableAudioWavelength = true;
    enableCalendarEvents = false;

    managePluginSettings = true;
  };

  programs.dank-calendar = {
    enable = true;
    systemd = {
      enable = true;
    };
  };

  programs.dux-files = {
    enable = true;

    systemd = {
      enable = true;
      target = "graphical-session.target";
      restartIfChanged = true;
    };

    portal = {
      enable = true; # register the dfiles backend with xdg-desktop-portal
      preferred = true; # prefer it for org.freedesktop.impl.portal.FileChooser
      desktop = "niri"; # which xdg.portal.config entry gets the preference, "common" by default
    };
  };

  programs.zen-browser = {

    enable = true;
    setAsDefaultBrowser = true;

    nativeMessagingHosts = [ pkgs.tridactyl-native ];

    policies.ExtensionSettings = {
      # uBlock Origin
      "uBlock0@raymondhill.net".installation_mode = "force_installed";
      # I still don't care about cookies
      "idcac-pub@guus.ninja".installation_mode = "force_installed";
      # Refined GitHub
      "{a4c4eda4-fb84-4a84-b4a1-f7c1cbf2a1ad}".installation_mode = "force_installed";
      # Return YouTube Dislike
      "{762f9885-5a13-4abd-9c77-433dcd38b8fd}".installation_mode = "force_installed";
      # Zhongwen
      "{dedb3663-6f13-4c6c-bf0f-5bd111cb2c79}".installation_mode = "force_installed";
      # official Tridactyl without new tab override
      "tridactyl.vim.betas.nonewtab@cmcaine.co.uk" = {
        install_url = "https://tridactyl.cmcaine.co.uk/betas/nonewtab/tridactyl_no_new_tab_beta-latest.xpi";
        installation_mode = "force_installed";
      };
    };

  };

  xdg.configFile."tridactyl/tridactylrc".text = ''
    sanitise tridactyllocal tridactylsync
    smoothscrollwizard
    unbind <C-f>
    unbindurl rlw-nuc:8888 c
    unbindurl rlw-nuc:8888 h
    unbindurl rlw-nuc:8888 i
    unbindurl rlw-nuc:8888 n
    unbindurl rlw-nuc:8888 o
    unbindurl rlw-nuc:8888 p
    unbindurl rlw-nuc:8888 r
    unbindurl rlw-nuc:8888 t
  '';

  programs.zathura = {
    enable = true;
  };

  programs.brave-origin.enable = true;

  programs.emacs = {
    enable = true;
    package = pkgs.emacs-pgtk;
    extraPackages = epkgs: with epkgs; [ treesit-grammars.with-all-grammars ];
  };

  services.emacs = {
    enable = true;
    startWithUserSession = "graphical";
  };

  programs.ghostty.enable = true;
  programs.cava.enable = true;
  programs.mpv.enable = true;
  programs.imv.enable = true;
  programs.obs-studio.enable = true;
  programs.libreoffice.enable = true;
  programs.discord.enable = true;
  programs.vscode.enable = true;

  home.packages = with pkgs; [
    (tree-sitter.withPlugins (_: tree-sitter.allGrammars))
    (hunspell.withDicts (d: [
      d.en_US
      d.cs_CZ
    ]))
    papirus-icon-theme
    thunderbird
    texliveFull
    tela-icon-theme
    adwaita-icon-theme
    filezilla
    kdePackages.kdenlive
    tor-browser
    gnucash
    blender
    gimp
    signal-desktop
    libsForQt5.qt5ct
    kdePackages.qt6ct
    heroic
    prismlauncher
    dosbox-x
    ardour
    zrythm
    lmms
  ];

}
