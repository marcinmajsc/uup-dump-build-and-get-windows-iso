# ESPEJO ESTANDAR - PowerShell
# GitLab -> GitHub: empuja ramas y etiquetas.
param(
    [string]$GithubRepo = $env:GITHUB_REPO
)

if (-not $env:GH_TOKEN) { throw "Define GH_TOKEN (variable de GitLab CI / local)" }
if (-not $GithubRepo) { $GithubRepo = "BENDER35/uup-dump-build-and-get-windows-iso-2026.git" }

$ErrorActionPreference = "Stop"
$url = "https://x-access-token:$($env:GH_TOKEN)@github.com/$GithubRepo"
git remote remove gitlab-mirror 2>$null
git remote add gitlab-mirror $url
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

git -c credential.helper= push --force --prune gitlab-mirror @specs
Write-Host "[ok] espejo GitLab -> GitHub actualizado"
