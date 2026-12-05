{ pkgs }:
title: command:
  let
    script = pkgs.writeShellScript "${title}-launcher" ''
      ${command}
      result=$?
      printf '\nComando finalizado (código %s).\n' "$result"
      read -r -p 'Pressione Enter para fechar… ' || true
      exit "$result"
    '';
  in
  "${pkgs.ghostty}/bin/ghostty --gtk-single-instance=false --title=${title} -e ${script}"
