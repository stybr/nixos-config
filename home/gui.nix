{
  pkgs,
  ...
}:

{

  imports = [
    ./zen.nix
    ./dux.nix
  ];

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "application/pdf" = "org.pwmt.zathura.desktop";
    };
  };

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

  programs.rbw = {
    enable = true;
    settings = {
      email = "antonin@stybr.com";
      base_url = "https://rlw-nuc.vimba-trench.ts.net:8443";
      pinentry = pkgs.pinentry-qt;
    };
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
    rstudio
  ];

}
