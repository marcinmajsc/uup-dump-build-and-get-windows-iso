# ESPEJO ESTANDAR - PowerShell
# GitHub -> GitLab: empuja ramas y etiquetas.
param(
    [string]$GitlabRepo = $env:GITLAB_REPO
)

if (-not $env:GITLAB_TOKEN) { throw "Define GITLAB_TOKEN (secreto de GitHub / variable local)" }
if (-not $GitlabRepo) { $GitlabRepo = "BENDER_5000/uup-dump-build-and-get-windows-iso-2026.git" }

$ErrorActionPreference = "Stop"
$url = "https://oauth2:$($env:GITLAB_TOKEN)@gitlab.com/$GitlabRepo"
git remote remove github-mirror 2>$null
git remote add github-mirror $url
git fetch --force --prune --tags origin | Out-Null

$refs = git for-each-ref --format="%(refname)" refs/remotes/origin/
$specs = @()
foreach ($ref in $refs) {
    $branch = $ref -replace '^refs/remotes/origin/', ''
    if ($branch -eq 'HEAD') { continue }
    $specs += "${ref}:refs/heads/${branch}"
}
if ($specs.Count -eq 0) { throw "No se encontraron ramas en origin" }
$specs += 'refs/tags/*:refs/tags/*'

git -c credential.helper= push --force --prune github-mirror @specs
Write-Host "[ok] espejo GitHub -> GitLab actualizado"
