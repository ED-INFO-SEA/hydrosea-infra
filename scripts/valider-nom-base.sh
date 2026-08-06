#!/bin/sh
set -eu
nom=${1:-}
if [ "${#nom}" -gt 63 ] || ! printf '%s' "$nom" | grep -Eq '^[a-z][a-z0-9_]{0,62}$'; then
  echo "Nom de base refusé : lettres ASCII minuscules, chiffres et underscore uniquement; premier caractère alphabétique; 63 caractères maximum." >&2
  exit 2
fi
