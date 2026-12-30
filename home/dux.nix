{
  config,
  inputs,
  pkgs,
  ...
}:

{
  imports = [
    inputs.dms.homeModules.dank-material-shell
    inputs.dms-plugin-registry.homeModules.default
    inputs.dcal.homeModules.default
    inputs.dfiles.homeModules.default
  ];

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
              id = "sysmon";
              popout = "processes";
              metrics = [
                {
                  device = "net";
                  vals = [
                    "down"
                    "up"
                  ];
                  compact = true;
                }
              ];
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
            {
              id = "sysmon";
              popout = "processes";
              metrics = [
                {
                  device = "cpu";
                  vals = [ "usage" ];
                }
                {
                  device = "memory";
                  vals = [ "used" ];
                }
              ];
            }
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

}
