# Agent Wazuh pour les machines Windows de RedOne (manager : SRV-WAZUH 10.2.1.51)
# A lancer EN ADMINISTRATEUR sur chaque machine Windows du domaine :
#   powershell -ExecutionPolicy Bypass -File \\RedOne.local\NETLOGON\wazuh-agent.ps1
# Groupe : windows-ad pour les contrôleurs de domaine, windows-membres pour les autres (voir agent-groups.sh)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$ver = '4.14.10-1'                      # même version que le manager
$msi = "$env:TEMP\wazuh-agent-$ver.msi"
$url = "https://packages.wazuh.com/4.x/windows/wazuh-agent-$ver.msi"

$nom = switch ($env:COMPUTERNAME) { 'REDONE' { 'SRV-AD' } default { $env:COMPUTERNAME } }
$dc = (Get-CimInstance Win32_ComputerSystem).DomainRole -ge 4
$groupe = if ($dc) { 'windows-ad' } else { 'windows-membres' }

if (Get-Service WazuhSvc -ErrorAction SilentlyContinue) { Write-Host "Agent Wazuh déjà présent sur $nom"; return }

# 1. Téléchargement depuis le dépôt officiel Wazuh et vérification de la signature
[Net.ServicePointManager]::SecurityProtocol = 'Tls12'
Invoke-WebRequest -Uri $url -OutFile $msi -UseBasicParsing
$sig = Get-AuthenticodeSignature $msi
Write-Host ("Signature : {0} ({1})" -f $sig.Status, $sig.SignerCertificate.Subject)
if ($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Subject -notmatch 'Wazuh') { Remove-Item $msi; throw 'Signature invalide : installation annulée' }

# 2. Installation silencieuse et enrôlement auprès du manager (port 1515)
$p = Start-Process msiexec.exe -Wait -PassThru -ArgumentList "/i `"$msi`" /qn /l*v `"$env:TEMP\wazuh-install.log`" WAZUH_MANAGER=10.2.1.51 WAZUH_AGENT_NAME=$nom WAZUH_AGENT_GROUP=$groupe"
Remove-Item $msi -Force
if ($p.ExitCode -ne 0) { throw "Echec de msiexec (code $($p.ExitCode)), voir $env:TEMP\wazuh-install.log" }
Start-Service WazuhSvc
Start-Sleep 10
$s = Get-Service WazuhSvc
Write-Host ("OK - {0} : agent Wazuh {1}, groupe {2}" -f $nom, $s.Status, $groupe) -ForegroundColor Green
