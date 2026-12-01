{ inputs, pkgs, ... }:

{
  imports = [
    inputs.zen-browser.homeModules.twilight
  ];

  programs.zen-browser = {

    enable = true;
    setAsDefaultBrowser = true;

    profiles.default = {
      id = 0;
      isDefault = true;
      settings = {
        "zen.welcome-screen.seen" = true;
        "startup.homepage_welcome_url" = "";
        "startup.homepage_welcome_url.additional" = "";
      };
      search = {
        force = true;
        default = "searxng";
        privateDefault = "searxng";
        engines.searxng = {
          name = "SearXNG";
          urls = [ { template = "http://rlw-nuc:8888/search?q={searchTerms}"; } ];
          definedAliases = [ "@s" ];
        };
      };
      pins = {
        "Wikipedia" = {
          id = "40b13195-86e1-4499-9fb5-dc3e6f940875";
          url = "https://en.wikipedia.org/wiki";
          isEssential = true;
          position = 1;
        };
        "Claude" = {
          id = "6f27d986-c3b7-4f33-be46-31beb4b397c6";
          url = "https://claude.ai/chat/";
          isEssential = true;
          position = 2;
        };
        "DeepL" = {
          id = "ab284f95-054e-4b69-9345-9281dd9c6226";
          url = "https://www.deepl.com/cs/translator";
          isEssential = true;
          position = 3;
        };
        "Lingea" = {
          id = "ba3516a8-9b6e-4e34-b5a9-585302cd98ae";
          url = "https://slovniky.lingea.cz/anglicko-cesky/";
          isEssential = true;
          position = 4;
        };
        "Genius" = {
          id = "359fccbc-4a5b-4eec-8fbe-ce1af26f4452";
          url = "https://genius.com/";
          isEssential = true;
          position = 5;
        };
        "Harmony" = {
          id = "05d3a995-caa9-4abb-a7fb-6c83af39e04f";
          url = "https://harmony.pulsewidth.org.uk/";
          isEssential = true;
          position = 6;
        };
        "Album of the Year" = {
          id = "a0edeb29-82ed-4631-9aa9-f406487b9f94";
          url = "https://www.albumoftheyear.org/";
          isEssential = true;
          position = 7;
        };
        "GitHub" = {
          id = "8d791a2a-6e99-46b7-abb8-73058efee24a";
          url = "https://github.com/";
          isEssential = true;
          position = 8;
        };
        "Codeberg" = {
          id = "b80487b4-42b2-4ed2-9c8d-07d554a7f39d";
          url = "https://codeberg.org/";
          isEssential = true;
          position = 9;
        };
      };
      spacesForce = true;
      spaces = {
        "Learn" = {
          id = "3cb603ac-84d1-48dc-800b-8c8106578def";
          icon = "📚️";
          position = 1000;
        };
        "Work" = {
          id = "c2324c29-cdaf-4f2b-935d-d95d3f604ebd";
          icon = "💵";
          position = 2000;
        };
        "Social" = {
          id = "5ab8ff43-21dd-4dbb-bb7f-469ec82e236a";
          icon = "💬";
          position = 3000;
        };
        "Homelab" = {
          id = "3e7ef48c-c2f4-4b45-923a-a65033f1a98b";
          icon = "🌐";
          position = 4000;
        };
      };
    };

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
  '';
}
