$installDir = "$HOME\bin"

New-Item -ItemType Directory -Force $installDir | Out-Null

Copy-Item .\create_repo.ps1 "$installDir\create-repos.ps1"


$oldPath = [Environment]::GetEnvironmentVariable("Path", "User")

if ($oldPath -notlike "*$installDir*") {
    [Environment]::SetEnvironmentVariable(
        "Path",
        "$oldPath;$installDir",
        "User"
    )
}

Write-Host "Installé dans $installDir"
