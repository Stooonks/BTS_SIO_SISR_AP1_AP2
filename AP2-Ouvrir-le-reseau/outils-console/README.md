# Outils console : piloter le routeur par le câble

[⬅ Retour à l'AP2](../README.md)

Tant que le routeur n'a ni adresse IP ni SSH (état de départ), on ne peut lui parler que par le **câble console** (USB-série, 9600 bauds, 8 bits, sans parité, 1 bit d'arrêt). Ces deux scripts PowerShell remplacent PuTTY.

| Script | Rôle | Usage |
|---|---|---|
| [`console-cisco.ps1`](console-cisco.ps1) | Terminal série interactif (comme PuTTY) | `powershell -ExecutionPolicy Bypass -File console-cisco.ps1 [-Port COM4]` · `Ctrl+]` pour quitter |
| [`cisco-cmd.ps1`](cisco-cmd.ps1) | Envoie un fichier de commandes IOS ligne par ligne, en attendant l'invite du routeur après chaque commande | `cisco-cmd.ps1 -Fichier ..\02-Securisation-du-routeur\01-securisation.txt` |

**Ordre d'application des fichiers de commandes :**

| Ordre | Fichier | Dossier |
|---|---|---|
| 0 | `00-etat-des-lieux-avant.txt` (relevé, rien n'est modifié) | [01-Etat-des-lieux](../01-Etat-des-lieux/) |
| 1 | `01-securisation.txt` | [02-Securisation-du-routeur](../02-Securisation-du-routeur/) |
| 2 | `02-reseau-et-journaux.txt` | [02-Securisation-du-routeur](../02-Securisation-du-routeur/) |
| 3 | `03-snmpv3-zabbix.txt` | [03-Supervision-du-routeur](../03-Supervision-du-routeur/) |
| 4 | `04-ntp.txt` | [03-Supervision-du-routeur](../03-Supervision-du-routeur/) |
| 5 | `05-visiteurs-ancienne-version.txt` *(remplacé par 7 et 8)* | [04-Reseau-Visiteurs](../04-Reseau-Visiteurs/) |
| 6 | `06-compte-sauvegarde.txt` | [05-Sauvegarde-de-la-configuration](../05-Sauvegarde-de-la-configuration/) |
| 7 | `07-visiteurs-g001.txt` | [04-Reseau-Visiteurs](../04-Reseau-Visiteurs/) |
| 8 | `08-visiteurs-switch.txt` | [04-Reseau-Visiteurs](../04-Reseau-Visiteurs/) |
| 9 | `09-journaux-loki.txt` | [03-Supervision-du-routeur](../03-Supervision-du-routeur/) |
