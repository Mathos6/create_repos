param(
    [switch]$Private
)

$ErrorActionPreference = "Continue"
$visibility = if ($Private) { "--private" } else { "--public" }

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Host "Erreur : git n'est pas installé." -ForegroundColor Red
    exit 1
}

if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
    Write-Host "Erreur : gh (GitHub CLI) n'est pas installé." -ForegroundColor Red
    exit 1
}

gh auth status *> $null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Erreur : gh n'est pas authentifié. Lance 'gh auth login' d'abord." -ForegroundColor Red
    exit 1
}

$dossier = Split-Path -Leaf (Get-Location)

try {
    $user = gh api user --jq .login
}
catch {
    Write-Host "Erreur : impossible de récupérer l'utilisateur GitHub." -ForegroundColor Red
    exit 1
}

Get-ChildItem -Directory | ForEach-Object {
    $dir = $_.Name
    $repoName = "${dossier}_$dir"

    try {
        Push-Location $dir

        if (Test-Path ".git") {
            Write-Host "→ $dir est déjà un repo git, skip init"
        }
        else {
            git init
        }

        # Equivalent de : find . -mindepth 1 -maxdepth 1 ! -name .git | wc -l
        $contenu = Get-ChildItem -Force | Where-Object { $_.Name -ne ".git" }
        if ($contenu.Count -eq 0) {
            "# $repoName" | Out-File -FilePath "README.md" -Encoding utf8
        }

        git add .
        git commit -m "1st commit" *> $null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "→ commit effectué"
        }
        else {
            Write-Host "→ rien à commit pour $dir"
        }

        gh repo view "$user/$repoName" *> $null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "Avertissement : $repoName existe déjà, on push juste dessus"
            git remote add origin "https://github.com/$user/$repoName.git" 2>$null
            $branch = git branch --show-current
            git push -u origin $branch
        }
        else {
            gh repo create $repoName $visibility --source=. --push
        }
    }
    finally {
        Pop-Location
    }
}
