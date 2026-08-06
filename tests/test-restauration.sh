#!/bin/sh
set -eu
racine=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
valides='hydrosea hydrosea_2 a'
invalides="nom espace
nom'apostrophe
nom;commande
-option
--help
$(printf 'a%.0s' $(seq 1 64))"
for nom in $valides; do sh "$racine/scripts/valider-nom-base.sh" "$nom"; done
printf '%s\n' "$invalides" | while IFS= read -r nom; do
  if sh "$racine/scripts/valider-nom-base.sh" "$nom" 2>/dev/null; then echo "Nom invalide accepté : $nom" >&2; exit 1; fi
done
temp=$(mktemp -d)
trap 'rm -f "$temp/test.dump" "$temp/test.dump.sha256" "$temp/test.restauration.journal"; rmdir "$temp"' EXIT
printf 'sauvegarde valide' > "$temp/test.dump"
(cd "$temp" && sha256sum test.dump > test.dump.sha256)
sh "$racine/scripts/verifier-somme-sauvegarde.sh" "$temp/test.dump"
printf 'altération' >> "$temp/test.dump"
if sh "$racine/scripts/verifier-somme-sauvegarde.sh" "$temp/test.dump" 2>/dev/null; then echo 'Sauvegarde altérée acceptée.' >&2; exit 1; fi
rm "$temp/test.dump.sha256"
if sh "$racine/scripts/verifier-somme-sauvegarde.sh" "$temp/test.dump" 2>/dev/null; then echo 'Somme absente acceptée par défaut.' >&2; exit 1; fi
sh "$racine/scripts/verifier-somme-sauvegarde.sh" "$temp/test.dump" --accepter-sans-somme
