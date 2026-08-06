#!/bin/sh
set -eu
fichier=${1:?Sauvegarde obligatoire.}
option=${2:-}
somme="$fichier.sha256"
journal="${fichier%.dump}.restauration.journal"
if [ ! -f "$somme" ]; then
  if [ "$option" = '--accepter-sans-somme' ]; then
    printf '%s resultat=somme_absente_acceptee sauvegarde=%s\n' "$(date -u +%FT%TZ)" "$fichier" >> "$journal"
    exit 0
  fi
  echo "Fichier de somme absent : $somme. Utiliser --accepter-sans-somme uniquement pour une sauvegarde ancienne explicitement approuvée." >&2
  printf '%s resultat=somme_absente_refusee sauvegarde=%s\n' "$(date -u +%FT%TZ)" "$fichier" >> "$journal"
  exit 4
fi
if (cd "$(dirname "$fichier")" && sha256sum -c "$(basename "$somme")"); then
  printf '%s resultat=somme_valide sauvegarde=%s\n' "$(date -u +%FT%TZ)" "$fichier" >> "$journal"
else
  printf '%s resultat=somme_invalide sauvegarde=%s\n' "$(date -u +%FT%TZ)" "$fichier" >> "$journal"
  echo 'Somme SHA-256 invalide : restauration refusée.' >&2
  exit 5
fi
