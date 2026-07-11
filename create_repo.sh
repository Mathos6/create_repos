set -uo pipefail
 
visibility="--public"
if [[ "${1:-}" == "--private" ]]; then
    visibility="--private"
fi
 
if ! command -v git &>/dev/null; then
    echo "Erreur : git n'est pas installé." >&2
    exit 1
fi
 
if ! command -v gh &>/dev/null; then
    echo "Erreur : gh (GitHub CLI) n'est pas installé." >&2
    exit 1
fi
 
if ! gh auth status &>/dev/null; then
    echo "Erreur : gh n'est pas authentifié. Lance 'gh auth login' d'abord." >&2
    exit 1
fi




dossier=$(basename "$(pwd)")
user=$(gh api user --jq .login) || {
    echo "Erreur : impossible de récupérer l'utilisateur GitHub."
    exit 1
}

for dir in */; do
    (
        dir="${dir%/}"
        repo_name="${dossier}_${dir}"
        cd "$dir" || exit

        if [ -d .git ]; then
            echo "→ $dir est déjà un repo git, skip init"
        else
            git init
        fi
        if [ "$(find . -mindepth 1 -maxdepth 1 ! -name .git | wc -l)" -eq 0 ]; then
            echo "# $repo_name" > README.md
        fi
        git add .
        git commit -m "1st commit" || echo "→ rien à commit pour $dir"

        if gh repo view "${user}/${repo_name}" &>/dev/null; then
            echo "Avertissement: ${repo_name} existe déjà, on push juste dessus"
            git remote add origin "https://github.com/${user}/${repo_name}.git" 2>/dev/null
            branch=$(git branch --show-current)
            git push -u origin "$branch"
        else
            gh repo create "$repo_name" $visibility --source=. --push
        fi
    )
done

