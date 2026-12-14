# Installe la configuration de la clinique dans ERPNext (Docker).
# Usage (PowerShell, ERPNext demarre) :
#   powershell -ExecutionPolicy Bypass -File .\install_docker.ps1
# Options si la detection automatique echoue :
#   -Container erp15-backend-1  -Site frontend
param([string]$Container = "", [string]$Site = "")

$dir = Split-Path -Parent $MyInvocation.MyCommand.Path

if (-not $Container) {
    $Container = docker ps --format "{{.Names}}" | Where-Object { $_ -match "^(erp|frappe).*backend" } | Select-Object -First 1
}
if (-not $Container) {
    Write-Host "Conteneur backend introuvable. Demarrez ERPNext (Docker Desktop) ou precisez -Container NOM."
    exit 1
}
Write-Host "Conteneur : $Container"

if (-not $Site) {
    $Site = docker exec $Container ls /home/frappe/frappe-bench/sites |
        Where-Object { $_ -and ($_ -notin @("assets", "apps.txt", "apps.json", "common_site_config.json")) } |
        Select-Object -First 1
}
if (-not $Site) {
    Write-Host "Site introuvable. Precisez -Site NOM (dossier dans frappe-bench/sites)."
    exit 1
}
Write-Host "Site : $Site"

$target = "/home/frappe/frappe-bench/apps/healthcare/healthcare"
docker exec $Container test -d $target
if ($LASTEXITCODE -ne 0) {
    Write-Host "L'application healthcare est introuvable dans le conteneur ($target)."
    exit 1
}

# root : les fichiers deja copies une fois appartiennent a root dans le conteneur
docker exec -u root $Container rm -rf /tmp/scripts
docker cp "$dir" "${Container}:/tmp/scripts"
$cmd = 'cp /tmp/scripts/*.py ' + $target + '/'
docker exec -u root $Container bash -c $cmd

foreach ($f in @("seed_clinique.run", "clinique_facture.installer", "clinique_email.installer", "clinique_api.installer", "clinique_rdv.run")) {
    Write-Host "=== $f"
    docker exec $Container bench --site $Site execute "healthcare.$f"
}
docker exec $Container bench --site $Site clear-cache
Write-Host "Termine. Ouvrez ERPNext dans le navigateur et rechargez avec Ctrl+Shift+R."
