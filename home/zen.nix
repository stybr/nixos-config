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
        "intl.accept_languages" = "en-US, en, cs";
        "browser.translations.neverTranslateLanguages" = "cs";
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
        "NixOS Search" = {
          id = "f9887616-27d1-4540-8e00-56ded1bafac9";
          url = "https://search.nixos.org/packages?channel=unstable";
          isEssential = true;
          position = 10;
        };
      };
      spacesForce = true;
      pinsForce = true;
      pinsForceAction = "remove";
      spaces = {
        "Work" = {
          id = "c2324c29-cdaf-4f2b-935d-d95d3f604ebd";
          icon = "💼";
          position = 2000;
          pins = {
            "ZČU" = {
              id = "b8fe3ccc-5694-4937-9c32-f50b0477b860";
              isFolderCollapsed = true;
              pins = {
                "Courseware" = {
                  id = "f3d52003-c8d4-4ff9-97d7-e9a910ad007f";
                  url = "https://courseware.zcu.cz/";
                };
                "Portal" = {
                  id = "9c3e38f6-7084-402c-a1df-497ab658522c";
                  url = "https://portal.zcu.cz/";
                };
                "Programming" = {
                  id = "7790686f-7e9b-4481-a031-0b127c620aad";
                  url = "https://programovani.kiv.zcu.cz/";
                };
                "Webmail" = {
                  id = "62e20f7a-c3a9-4339-af78-99dd7a5d72e6";
                  url = "https://webmail.zcu.cz/";
                };
                "GeoGebra" = {
                  id = "b617bd29-88be-4ba8-b927-63b308d4f902";
                  url = "https://www.geogebra.org/calculator";
                };
                "FAV-ZCU-Bc" = {
                  id = "516fa8d5-2f72-4e99-917a-45820e489639";
                  url = "https://github.com/FZnachor/FAV-ZCU-Bc";
                };
                "Exercise Generator" = {
                  id = "3bdf6bea-3d5f-457f-af9c-5d9220f6783f";
                  url = "https://home.zcu.cz/~sviglerv/generator_prikladu.html";
                };
              };
            };
            "Radovánek" = {
              id = "eec09851-0691-457d-91d8-5d78cdb1095e";
              isFolderCollapsed = true;
              pins = {
                "IDDM" = {
                  id = "a7c8f468-0c9a-42ed-8b20-9afdadc1378d";
                  url = "https://radovanek.iddm.cz/admin/home";
                };
                "Personis" = {
                  id = "f6590a26-a573-4f04-8510-b78c1adc5e08";
                  url = "https://www.personis.cz/prihlaseni";
                };
                "micro:bit" = {
                  id = "037b6053-ab50-4db0-afa7-a8918f6c658c";
                  url = "https://makecode.microbit.org/";
                };
                "Scratch" = {
                  id = "60bad678-e809-4ab3-aee5-e906891c6425";
                  url = "https://scratch.mit.edu/";
                };
              };
            };
            "Websites" = {
              id = "511e1265-6cd8-4cf3-b078-3a252da526f8";
              isFolderCollapsed = true;
              pins = {
                "Sofronka" = {
                  id = "0462ef99-c94c-4d22-87b6-65ca277bcb57";
                  url = "https://www.sofronka.cz/";
                };
                "Active24" = {
                  id = "0e8cd051-91df-472d-87f9-7fe15c41f01d";
                  url = "https://admin.active24.cz/";
                };
                "Active24 Webmail" = {
                  id = "f7b1da0b-f9d0-4845-910f-65edccd57083";
                  url = "https://mail.active24.cz/";
                };
                "Migadu" = {
                  id = "ad342c22-a4df-4bac-8dcd-8a7969721202";
                  url = "https://admin.migadu.com/";
                };
              };
            };
            "Social" = {
              id = "9911f763-2ea3-42de-a19c-16af0ce6d4e8";
              isFolderCollapsed = true;
              pins = {
                "Discord" = {
                  id = "60992de8-9f85-48b8-afd8-31ba73c9c3e5";
                  url = "https://discord.com/app";
                };
                "Facebook" = {
                  id = "e2309203-cc59-4e76-9aeb-17f17c2577ac";
                  url = "https://www.facebook.com/";
                };
                "Instagram" = {
                  id = "9319f4d4-aa6f-4048-8cb5-5a9fc23a4728";
                  url = "https://www.instagram.com/direct/inbox/";
                };
                "LinkedIn" = {
                  id = "af180fca-ebae-4333-8d21-c68a087ae33a";
                  url = "https://www.linkedin.com/feed/";
                };
                "Messenger" = {
                  id = "4b2b742a-0e2a-4b4f-8ce3-2f60a8106589";
                  url = "https://www.messenger.com/";
                };
              };
            };
          };
        };
        "Personal" = {
          id = "3e7ef48c-c2f4-4b45-923a-a65033f1a98b";
          icon = "🏠";
          pins = {
            "Homelab" = {
              id = "734034e0-0d87-4b61-9acd-a6c3de872357";
              isFolderCollapsed = true;
              pins = {
                "Beszel" = {
                  id = "c4e134d4-9188-4297-915a-b29460662100";
                  url = "http://rlw-nuc:8090/";
                };
                "Navidrome" = {
                  id = "faf5a2c4-9ef4-4c39-bf50-d173eb8a6330";
                  url = "http://rlw-nuc:4533/";
                };
                "RustiCal" = {
                  id = "6f3792fa-146b-4cf8-b130-97292a3c95b3";
                  url = "http://rlw-nuc:4000/frontend/";
                };
                "Tidarr" = {
                  id = "3e5ff15c-f1cf-48ca-b49a-ca656216bf54";
                  url = "http://rlw-nuc:8484/";
                };
                "qBittorrent" = {
                  id = "a3ddf127-6ec7-4080-b120-66b04051167d";
                  url = "http://rlw-nuc:8080/";
                };
                "Tailscale" = {
                  id = "6f1b82e9-3a3c-45b0-bb49-d1bc93d318b0";
                  url = "https://login.tailscale.com/admin/machines";
                };
                "Vaultwarden" = {
                  id = "9e102af7-7c8b-4b99-b2ca-cbe7f51c3a84";
                  url = "https://rlw-nuc.vimba-trench.ts.net:8443/#/login";
                };
              };
            };
            "Music" = {
              id = "00465b5f-c6f8-4d67-8a89-a576ba935a2c";
              isFolderCollapsed = true;
              pins = {
                "Album of the Year" = {
                  id = "a0edeb29-82ed-4631-9aa9-f406487b9f94";
                  url = "https://www.albumoftheyear.org/";
                };
                "Genius" = {
                  id = "359fccbc-4a5b-4eec-8fbe-ce1af26f4452";
                  url = "https://genius.com/";
                };
                "Harmony" = {
                  id = "05d3a995-caa9-4abb-a7fb-6c83af39e04f";
                  url = "https://harmony.pulsewidth.org.uk/";
                };
                "LiveMixtapes" = {
                  id = "39c37a35-b00e-45c9-98c8-da1e3c8535cb";
                  url = "https://livemixtapes.com/";
                };
              };
            };
          };
        };
      };
    };

    nativeMessagingHosts = [ pkgs.tridactyl-native ];

    policies.ExtensionSettings = {
      # uBlock Origin
      "uBlock0@raymondhill.net" = {
        installation_mode = "force_installed";
        default_area = "menupanel";
      };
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
        default_area = "menupanel";
      };
      # Bitwarden
      "{446900e4-71c2-419f-a6a7-df9c091e268b}" = {
        installation_mode = "force_installed";
      };
    };

    policies."3rdparty".Extensions."{446900e4-71c2-419f-a6a7-df9c091e268b}" = {
      environment.base = "https://rlw-nuc.vimba-trench.ts.net:8443";
    };

    policies.PasswordManagerEnabled = false;
    policies.OfferToSaveLogins = false;

  };

  xdg.configFile."tridactyl/tridactylrc".text = ''
    sanitise tridactyllocal tridactylsync
    smoothscrollwizard
    unbind <C-f>
  '';

}
