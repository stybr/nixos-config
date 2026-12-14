{ config, pkgs, ... }:

{
  services.audiobookshelf = {
    enable = true;
    host = "0.0.0.0";
    port = 8000;
  };

  users.users.audiobookshelf.extraGroups = [ "media" ];

  systemd.services.audiobookshelf = {
    requires = [ "data-audio.mount" ];
    after = [ "data-audio.mount" ];
  };

}
