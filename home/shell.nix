{ pkgs, ... }:

let
  # Doplní tagy audioknihy, které yt-dlp/ffmpeg neumí:
  # - podtitulek: m4a/m4b -> iTunes freeform ----:com.apple.iTunes:SUBTITLE,
  #   mp3 -> ID3 TIT3 (prázdný podtitulek = beze změny)
  # - rok (date): z desc.txt ve složce souboru, řádek "Natočeno", jinak
  #   "Premiéra"; když tam rok není, zkrátí stávající datum (20261212) na rok
  # Použití: audio-tags SOUBOR [PODTITULEK]
  audioTags = pkgs.writers.writePython3Bin "audio-tags"
    { libraries = [ pkgs.python3Packages.mutagen ]; }
    ''
      import re
      import sys
      from pathlib import Path

      from mutagen.id3 import ID3, TDRC, TIT3
      from mutagen.mp4 import MP4, MP4FreeForm

      YEAR = r"\b(19\d\d|20\d\d)\b"


      def year_from_desc(text):
          for label in ("Natočeno", "Premiéra"):
              m = re.search(label + r"[^\n]*?" + YEAR, text)
              if m:
                  return m.group(1)
          return None


      path = Path(sys.argv[1])
      # yt-dlp prázdný podtitulek nepředá vůbec, proto argv[2] nemusí být
      subtitle = " ".join(sys.argv[2:]).strip()
      desc = path.parent / "desc.txt"
      year = None
      if desc.exists():
          year = year_from_desc(desc.read_text(encoding="utf-8"))
      suffix = path.suffix.lower()

      if suffix in (".m4a", ".m4b", ".mp4"):
          f = MP4(path)
          if subtitle:
              key = "----:com.apple.iTunes:SUBTITLE"
              f[key] = [MP4FreeForm(subtitle.encode())]
          old = str((f.get("\xa9day") or [""])[0])
          if year or old:
              f["\xa9day"] = [year or old[:4]]
          f.save()
      elif suffix == ".mp3":
          f = ID3(path)
          if subtitle:
              f.setall("TIT3", [TIT3(encoding=3, text=subtitle)])
          old = str(f["TDRC"].text[0]) if "TDRC" in f else ""
          if year or old:
              f.setall("TDRC", [TDRC(encoding=3, text=year or old[:4])])
          f.save()
    '';
in
{
  programs.fish = {
    enable = true;
    generateCompletions = true;
    shellInit = ''
      set -gx EDITOR "emacsclient -c"
      set -gx SUDO_EDITOR "emacsclient -c"
      fish_add_path $HOME/.local/bin
      fish_add_path $HOME/.config/emacs/bin
      fish_vi_key_bindings
    '';
    shellAbbrs = {
      kcs = "kdeconnect-cli -n rlw-phone --share";
      low = "libreoffice --writer";
      loc = "libreoffice --calc";
      loi = "libreoffice --impress";
      lod = "libreoffice --draw";
      ydap = "yt-dlp -x --audio-format best -o '%(chapter_number,playlist_index)02d.%(ext)s' --parse-metadata '%(chapter_number,playlist_index)s:%(meta_track)s' --parse-metadata '%(chapter,playlist_title)s:%(meta_album)s' --embed-metadata --embed-thumbnail --embed-chapters --write-info-json --write-description --write-thumbnail --write-subs --sub-langs all";
      yda = "yt-dlp -f ba --embed-metadata --embed-thumbnail --embed-chapters -x --download-archive .archive-file";
      ydav = "yt-dlp -f b --embed-metadata --embed-thumbnail --embed-chapters -x --download-archive .archive-file";
      nrs = "sudo nixos-rebuild switch --flake /home/stybr/nixos-config";
      nfu = "sudo nix flake update --flake /home/stybr/nixos-config";
      gc = "git clone";
      gd = "git diff";
      gaa = "git add -A";
      gcm = "git commit -m";
      z = "zathura --mode=fullscreen";
      se = "sudoedit";
      ec = "emacsclient -cn";
      sst = "sudo systemctl start";
      sse = "sudo systemctl enable --now";
      ssd = "sudo systemctl disable";
      ssr = "sudo systemctl restart";
      ss = "systemctl status";
      sus = "systemctl --user status";
      sut = "systemctl --user start";
      sue = "systemctl --user enable --now";
      sud = "systemctl --user disable";
      sur = "systemctl --user restart";
      sure = "systemctl --user restart emacs";
      tp = "trash put";
      te = "trash empty";
      tea = "trash empty --all";
      cx = "chmod a+x";
      pk = "k";
      juu = "journalctl --user -u";
      jut = "journalctl --user -t";
      ju = "journalctl -u";
      cdd = "cd ~/.config/doom";
      cdn = "cd ~/nixos-config";
    };

    functions.ydar = {
      description = "Stáhne audioknihu z mujrozhlas.cz na rlw-nuc do /data/audio/rozhlas/Autor/Název knihy/ (-a \"Autor\", když ho web neuvádí; -n názvy dílů z webu)";
      body = ''
        # Stahuje se vždy přímo na rlw-nuc: když funkci spustíš jinde, pošle ji
        # přes ssh na rlw-nuc se stejnými argumenty (výstup vidíš u sebe)
        if test $hostname != rlw-nuc
            ssh -t rlw-nuc ydar (string escape -- $argv)
            return
        end

        # -a "Autor": ruční autor pro pořady, které ho v názvu dílu neuvádějí
        # (Střípky z archivu: jen "Krysař" místo "Viktor Dyk: Krysař"); ostatní
        # argumenty (URL, přepínače yt-dlp) jdou beze změny dál do yt-dlp
        # -n: název stopy "1. Název dílu z webu" místo "1. díl" (pro knihy,
        # jejichž díly mají vlastní názvy, např. Staré pověsti české)
        argparse --ignore-unknown 'a/autor=' 'n/nazvy' -- $argv; or return 1

        pushd /data/audio/rozhlas; or return 1

        # Šablony: složka Autor/Název knihy a číslo dílu. Číslo se bere ze skutečného
        # čísla dílu (episode_number), ne z pořadí v playlistu, aby chybějící díl
        # na webu neposunul číslování; když chybí, použije se 1.
        # Soubor: 01.m4a, tagy: 1 / "1. díl" (formát d, aby yt-dlp nedoplňoval nuly)
        set -l dir '%(meta_artist|Neznámý autor)s/%(meta_album,playlist_title,title)s'
        set -l filenum '%(episode_number,chapter_number,playlist_index|01)02d'
        set -l num '%(episode_number,chapter_number,playlist_index|1)d'

        # Jen audio v nejlepší dostupné kvalitě
        set -l opts -x --audio-format best

        # Výstup: Autor/Název/01.m4a a cover.jpg; popisy dílů se neukládají,
        # anotace knihy (z playlistu) se uloží jako desc.description
        set -a opts -o "$dir/$filenum.%(ext)s"
        set -a opts -o "thumbnail:$dir/cover"
        set -a opts -o 'description:' -o 'pl_description:desc'

        # Tagy: číslo stopy, název dílu; z "Autor: Název. Podtitulek" autor, album
        # (jen název) a podtitulek (book_subtitle, zapíše ho audio-subtitle níže)
        set -a opts --parse-metadata "$num:%(meta_track)s"
        set -a opts --parse-metadata "$num. díl:%(meta_title)s"
        set -a opts --parse-metadata '%(chapter,title)s:^(?P<meta_artist>[^:]+): (?P<meta_album>.+?)(?:\. (?P<book_subtitle>.+))?$'

        # Když regex výše album nenajde (název dílu bez "Autor: "), vezme se
        # název playlistu, stejně jako u složky; jinak zůstane album z regexu
        set -a opts --parse-metadata '%(meta_album,playlist_title,title)s:%(meta_album)s'

        # Autor z -a přepíše ten z regexu. Je zabalený jako výchozí hodnota
        # neexistujícího pole, protože jednoslovný autor ("Kosmas") by yt-dlp
        # jinak bral jako název pole a zapsal "NA"
        if set -q _flag_autor
            set -a opts --parse-metadata "%(ydar_autor|$_flag_autor)s:%(meta_artist)s"
        end

        # S -n přepíše název stopy "N. díl" z výše na "N. Název dílu z webu".
        # Když název dílu začíná přesně názvem playlistu a ": " ("Anglické listy:
        # První dojmy"), tahle předpona se odstraní; jinak zůstane beze změny.
        # Do regexu jde "playlist\nnázev dílu"; (?P=ydar_pl) je zpětný odkaz,
        # takže předpona musí odpovídat názvu playlistu znak po znaku
        if set -q _flag_nazvy
            set -a opts --parse-metadata "%(playlist_title|)s"\n'%(title)s:^(?P<ydar_pl>.+)?\n(?:(?P=ydar_pl): )?(?P<ydar_dil>.*)$'
            set -a opts --parse-metadata "$num. %(ydar_dil,title)s:%(meta_title)s"
        end

        # Popis v tazích (description i synopsis): pryč windowsové konce řádků (\r,
        # např. Střípky z archivu), obecná reklama Vltavy, HTML -> text
        set -a opts --replace-in-metadata description '\r' ""
        set -a opts --replace-in-metadata description '(?s)^<p>Máte rádi mluvené slovo.*' ""
        set -a opts --replace-in-metadata description '<br ?/?>\n?|</p>\s*<p>' '\n'
        set -a opts --replace-in-metadata description '<[^>]+>' ""
        set -a opts --replace-in-metadata description '&nbsp;|\xa0' ' '
        set -a opts --replace-in-metadata description '&amp;' '&'
        set -a opts --replace-in-metadata description '[ \t]+(\n|$)' '\1'
        set -a opts --replace-in-metadata description '\n{3,}' '\n\n'
        set -a opts --replace-in-metadata description '^\s+|\s+$' ""

        set -a opts --embed-metadata --embed-thumbnail --embed-chapters
        set -a opts --write-description --write-thumbnail --write-subs --sub-langs all

        # desc.txt: anotaci z playlistu převede z HTML na text a přesune do složky knihy;
        # u samostatného dílu (bez playlistu) zapíše jeho už vyčištěný popis
        set -a opts --exec 'after_move:d=$(dirname %(filepath)q); if [ -f desc.description ]; then sed -Ez -e "s#\r##g" -e "s#<br ?/?>\n?#\n#g" -e "s#</p>\s*<p>#\n#g" -e "s#<[^>]+>##g" -e "s#&nbsp;# #g" -e "s#&amp;#\&#g" -e "s#[ \t]+\n#\n#g" -e "s#\n{3,}#\n\n#g" -e "s#^\s+|\s+\$##g" desc.description > "$d/desc.txt" && echo >> "$d/desc.txt" && rm desc.description; elif [ -z %(playlist_index|)q ] && [ ! -e "$d/desc.txt" ]; then printf "%%s\n" %(description)q > "$d/desc.txt"; fi; true'

        # Podtitulek (m4a freeform SUBTITLE / mp3 TIT3) a rok nahrávky z desc.txt;
        # musí běžet až po exec výše, který desc.txt vytváří
        set -a opts --exec 'after_move:${audioTags}/bin/audio-tags %(filepath)q %(book_subtitle|)q'

        yt-dlp $opts $argv
        set -l st $status
        popd
        return $st
      '';
    };

    functions.ydpod = {
      description = "Stáhne podcast z RSS feedu na rlw-nuc do /data/audio/podcasts/Název/";
      body = ''
        # Stáhne podcast z RSS feedu na rlw-nuc do /data/audio/podcasts/<Název>/:
        # epizody s tagy a obrázkem, cover.jpg a desc.txt podcastu.
        # .archive-file hlídá už stažené epizody.
        # Použití: ydpod URL_RSS [další volby yt-dlp]
        # Stahuje se vždy přímo na rlw-nuc: když funkci spustíš jinde, pošle ji
        # přes ssh na rlw-nuc se stejnými argumenty (výstup vidíš u sebe)
        if test $hostname != rlw-nuc
            ssh -t rlw-nuc ydpod (string escape -- $argv)
            return
        end

        set -l rss (curl -sL $argv[1] | string collect); or return 1

        # Údaje o podcastu přímo z RSS (yt-dlp je nečte); unesc převede XML/HTML
        # entity (&amp; &#x10C; …) na znaky
        set -l unesc ${pkgs.python3}/bin/python3 -c 'import html, sys; sys.stdout.write(html.unescape(sys.stdin.read()))'
        set -l author (string match -rg '<itunes:author>(?:<!\[CDATA\[)?(.*?)(?:\]\]>)?</itunes:author>' -- $rss | $unesc)
        set -l genre (string match -rg '<itunes:category text="([^"]*)"' -- $rss | $unesc)
        set -l lang (string match -rg '<language>(?:<!\[CDATA\[)?(.*?)(?:\]\]>)?</language>' -- $rss | $unesc)
        set -l cover (string match -rg '<itunes:image href="([^"]*)"' -- $rss | $unesc)
        set -l desc (string match -rg '(?s)<description>(?:<!\[CDATA\[)?(.*?)(?:\]\]>)?</description>' -- $rss | string collect | $unesc | string collect)

        # Složka podcastu podle jeho názvu v RSS (lomítka -> pomlčky)
        set -l title (string match -rg '<title>(?:<!\[CDATA\[)?(.*?)(?:\]\]>)?</title>' -- $rss | $unesc | string replace -a / -)
        test -n "$title"; or begin; echo "ydpod: v RSS chybí název podcastu" >&2; return 1; end
        mkdir -p "/data/audio/podcasts/$title"; and pushd "/data/audio/podcasts/$title"; or return 1

        # Kontrola: vypíše, co se z RSS vytáhlo, a varuje, když něco chybí
        # nebo v tom zůstalo XML/HTML (= nestandardní feed, zkontroluj tagy)
        echo "ydpod: autor: $author | žánr: $genre | jazyk: $lang"
        set -l missing
        test -n "$author"; or set -a missing autor
        test -n "$genre"; or set -a missing žánr
        test -n "$lang"; or set -a missing jazyk
        test -n "$cover"; or set -a missing obal
        test -n "$desc"; or set -a missing popis
        test -n "$missing"; and echo "ydpod: VAROVÁNÍ – v RSS se nenašlo: "(string join ', ' $missing) >&2
        string match -qr '&#?\w+;|CDATA|<' -- "$author $genre $lang"; and echo "ydpod: VAROVÁNÍ – v autorovi/žánru/jazyce zůstalo XML nebo HTML, zkontroluj tagy" >&2

        # cover.jpg a desc.txt (popis podcastu z HTML na text)
        test -n "$cover"; and curl -sL -o cover.jpg $cover
        test -n "$desc"; and printf '%s' $desc | sed -Ez -e 's#<br ?/?>\n?#\n#g' -e 's#</p>\s*<p>#\n#g' -e 's#<[^>]+>##g' -e 's#&nbsp;# #g' -e 's#&amp;#\&#g' -e 's#\n{3,}#\n\n#g' -e 's#^\s+|\s+$##g' > desc.txt; and echo >> desc.txt

        # Autor, žánr a jazyk do tagů každé epizody (přes ffmpeg při zápisu metadat)
        set -l meta
        test -n "$author"; and set -a meta -metadata (string escape -- "artist=$author") -metadata (string escape -- "album_artist=$author")
        test -n "$genre"; and set -a meta -metadata (string escape -- "genre=$genre")
        test -n "$lang"; and set -a meta -metadata (string escape -- "language=$lang")

        # Datum vydání: RRRR-MM-DD, a když RSS uvádí i čas, tak s časem (UTC),
        # aby se správně seřadily díly vydané v jeden den (dvojtečky v čase nejdou
        # zapsat přímo, yt-dlp je bere jako oddělovač, proto -, pak nahradit za :)
        # (u mp3 ffmpeg z data s časem uloží jen rok, proto ho po stažení
        # dopíše mutagen v --exec na konci)
        # Koncovka podle skutečného formátu audia: některé feedy uvádějí mp3, ale
        # posílají m4a. Stáhne se jako .mp4 a -x pak zjistí skutečný kodek a uloží
        # .mp3 nebo .m4a (audio se jen kopíruje, nepřevádí)
        # -f ba/b: některé servery posílají audio jako application/octet-stream,
        # yt-dlp ho pak nepozná jako čistě zvukový formát; b vezme ten jediný soubor
        yt-dlp -f ba/b -x -o '%(title)s.%(ext)s' --download-archive .archive-file \
          --parse-metadata 'video:%(x|mp4)s:(?P<ext>.+)' \
          --parse-metadata '%(playlist_title)s:%(meta_album)s' \
          --parse-metadata '%(upload_date>%Y-%m-%d)s:%(meta_date)s' \
          --parse-metadata '%(timestamp>%Y-%m-%dT%H-%M-%S)s:(?P<meta_date>\d.+)' \
          --replace-in-metadata meta_date 'T(\d\d)-(\d\d)-(\d\d)$' 'T\1:\2:\3' \
          --replace-in-metadata description '<br ?/?>\n?|</p>\s*<p>' '\n' \
          --replace-in-metadata description '<[^>]+>' "" \
          --replace-in-metadata description '&nbsp;' ' ' \
          --replace-in-metadata description '&amp;' '&' \
          --replace-in-metadata description '\n{3,}' '\n\n' \
          --replace-in-metadata description '^\s+|\s+$' "" \
          --parse-metadata 'description:(?s)(?P<meta_comment>.+)' \
          --ppa "Metadata:$meta" \
          --embed-metadata --embed-thumbnail \
          --exec 'after_move:case %(filepath)q in *.mp3) ${pkgs.python3.withPackages (p: [ p.mutagen ])}/bin/python3 -c "import sys; from mutagen.id3 import ID3, TDRC; t = ID3(sys.argv[1]); t.setall(\"TDRC\", [TDRC(encoding=3, text=sys.argv[2])]) if len(sys.argv) > 2 else None; t.save()" %(filepath)q %(meta_date|)q;; esac' \
          $argv
        set -l st $status
        popd
        return $st
      '';
    };

  };

  programs.yazi = {
    enable = true;
    plugins = {
      mediainfo = pkgs.yaziPlugins.mediainfo;
    };
    settings = {
      plugin = {
        prepend_preloaders = [
          {
            mime = "{audio,video,image}/*";
            run = "mediainfo";
          }
        ];
        prepend_previewers = [
          {
            mime = "{audio,video,image}/*";
            run = "mediainfo";
          }
        ];
      };
    };
  };

}
