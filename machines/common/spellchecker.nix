{ pkgs, ... }:
let
  spellchecker = pkgs.hunspell.withDicts (dicts: [
    dicts.en_US
    dicts.pt_BR
  ]);
in
{
  home.packages = [ spellchecker ];
  home.sessionVariables.DICPATH = "${spellchecker}/share/hunspell";
}
