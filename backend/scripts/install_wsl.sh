#!/bin/bash
# Installe la configuration de la clinique dans ERPNext (WSL).
# Usage (dans Ubuntu) :  bash install_wsl.sh
# Variables : BENCH (defaut ~/frappe-bench), SITE (defaut clinique.localhost)
BENCH="${BENCH:-$HOME/frappe-bench}"
SITE="${SITE:-clinique.localhost}"
DIR="$(cd "$(dirname "$0")" && pwd)"

cp "$DIR"/*.py "$BENCH/apps/healthcare/healthcare/" || exit 1
cd "$BENCH" || exit 1
for f in seed_clinique.run clinique_facture.installer clinique_email.installer clinique_api.installer clinique_rdv.run; do
  echo "=== $f"
  bench --site "$SITE" execute "healthcare.$f"
done
bench --site "$SITE" clear-cache
echo "Termine. Ouvrez http://$SITE:8000 et rechargez avec Ctrl+Shift+R."
