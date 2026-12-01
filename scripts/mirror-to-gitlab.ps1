# ESPEJO ESTANDAR - PowerShell (corregido)
# GitHub -> GitLab: empuja ramas y etiquetas.
param(
    [string]$GitlabRepo = $env:GITLAB_REPO
)

$ErrorActionPreference = "Stop"
# Disponible en PowerShell 7.3+; inofensivo en Windows PowerShell 5.1.
$PSNativeCommandUseErrorActionPreference = $true

function Assert-LastExit {
    param([string]$Message)
    if ($LASTEXITCODE -ne 0) { throw "$Message (codigo $LASTEXITCODE)" }
}

if (-not $env:GITLAB_TOKEN) { throw "Define GITLAB_TOKEN (secreto/variable local)" }
if (-not $GitlabRepo) { $GitlabRepo = "BENDER_5000/uup-dump-build-and-get-windows-iso-2026.git" }

$url = "https://oauth2:$($env:GITLAB_TOKEN)@gitlab.com/$GitlabRepo"
$remote = "gitlab-mirror"

git remote remove $remote 2>$null
git remote add $remote $url
Assert-LastExit "git remote add"

if ((git rev-parse --is-shallow-repository) -eq "true") {
    git fetch --unshallow --tags origin
    Assert-LastExit "git fetch --unshallow"
}
git fetch --force --prune --tags origin
Assert-LastExit "git fetch origin"

$refs = git for-each-ref --format="%(refname)" refs/remotes/origin/
Assert-LastExit "git for-each-ref"
$specs = @()
foreach ($ref in $refs) {
    $branch = $ref -replace '^refs/remotes/origin/', ''
    if ($branch -eq 'HEAD') { continue }
    $specs += "${ref}:refs/heads/${branch}"
}
if ($specs.Count -eq 0) { throw "No se encontraron ramas en origin" }
$specs += 'refs/tags/*:refs/tags/*'

git -c credential.helper= push --force --prune $remote @specs
Assert-LastExit "git push"

Write-Host "[ok] espejo GitHub -> GitLab actualizado"
