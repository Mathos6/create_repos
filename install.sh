#!/usr/bin/env bash
#
# install.sh
#
# Installe create_repo.sh en tant que commande globale "create-repos"
# (copie dans ~/.local/bin, qui doit être dans le PATH).

set -euo pipefail

install_dir="$HOME/.local/bin"
mkdir -p "$install_dir"

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

cp "$script_dir/create_repo.sh" "$install_dir/create-repos"
chmod +x "$install_dir/create-repos"

echo "Installé : $install_dir/create-repos"

if [[ ":$PATH:" != *":$install_dir:"* ]]; then
    echo ""
    echo "⚠️  $install_dir n'est pas dans ton PATH."
    echo "Ajoute cette ligne à ton ~/.bashrc ou ~/.zshrc :"
    echo ""
    echo "  export PATH=\"\$HOME/.local/bin:\$PATH\""
    echo ""
else
    echo "Tu peux maintenant lancer 'create-repos' depuis n'importe quel dossier."
fi
