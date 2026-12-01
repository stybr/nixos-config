{ config, pkgs, ... }:

{
  clan.core.vars.generators.searx = {
    files.env = { };
    runtimeInputs = [ pkgs.openssl ];
    script = ''
      printf 'SEARX_SECRET_KEY=%s\n' "$(openssl rand -hex 32)" > "$out"/env
    '';
  };

  services.searx = {
    enable = true;
    environmentFile = config.clan.core.vars.generators.searx.files.env.path;
    settings.server = {
      port = 8888;
      bind_address = "0.0.0.0";
      secret_key = "$SEARX_SECRET_KEY";
    };
  };
}
