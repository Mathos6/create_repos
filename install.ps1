$installDir = "$HOME\bin"

New-Item -ItemType Directory -Force $installDir | Out-Null

Copy-Item .\create_repo.ps1 "$installDir\create-repos.ps1"

Write-Host "Installé dans $installDir"
