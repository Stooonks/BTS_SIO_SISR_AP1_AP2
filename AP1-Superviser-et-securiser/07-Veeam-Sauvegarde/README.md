# 07 – Veeam : sauvegarder et savoir restaurer

[⬅ Retour à l'AP1](../README.md)

> **En une phrase :** chaque nuit, **Veeam Agent** sauvegarde les serveurs sur **SRV-VEEAM**, qui recopie ensuite tout sur le **TrueNAS**. Si un fichier, ou un serveur entier, est perdu ou chiffré par un rançongiciel, on peut le **restaurer**.

| | |
|---|---|
| **Serveur de sauvegarde** | **SRV-VEEAM** – Windows Server 2025 – `10.2.1.53` / `192.168.100.211` |
| **Logiciel** | Veeam Agent for Microsoft Windows **6.0** (édition gratuite), installé sur chaque machine sauvegardée |
| **Dépôt** | disque `S:` de 300 Go, partage `\\SRV-VEEAM\Sauvegardes`, **chiffré** (BitLocker + SMB chiffré) |
| **Machines sauvegardées** | SRV-AD (« Sauvegarde SRV-AD ») et SRV-AD2 (« Sauvegarde SRV-AD2 ») chaque nuit à 0 h 30. Veeam est aussi installé sur POSTE-1 et POSTE-2 (job à créer depuis l'interface). |
| **Conservation** | 14 points de restauration (14 jours) |

---

## 1. Comment ça marche : la règle 3-2-1

```mermaid
flowchart LR
    subgraph C1["Copie 1 – production"]
        AD["SRV-AD<br/>partage Z:"]
        AD2["SRV-AD2"]
    end
    subgraph C2["Copie 2 – serveur de sauvegarde"]
        V["SRV-VEEAM<br/>S:\Sauvegardes<br/>🔒 BitLocker · 14 jours"]
    end
    subgraph C3["Copie 3 – autre support"]
        N["TrueNAS<br/>🔒 dataset ZFS chiffré<br/>📸 snapshots 7 jours"]
    end
    AD -- "Veeam Agent<br/>0 h 30" --> V
    AD2 -- "Veeam Agent<br/>0 h 30" --> V
    V -- "copie miroir<br/>4 h 00" --> N
    V -. "état des sauvegardes<br/>toutes les 15 min" .-> Z["Zabbix + Grafana"]
```

| Étape | Quand | Quoi |
|---|---|---|
| 1. Sauvegarde | 0 h 30 | Veeam Agent sauvegarde chaque contrôleur de domaine sur `\\SRV-VEEAM\Sauvegardes` |
| 2. Copie | 4 h 00 | SRV-VEEAM recopie tout le dépôt sur le TrueNAS (`robocopy`) |
| 3. Snapshot | 5 h 00 | Le TrueNAS fige une « photo » de la copie, impossible à modifier depuis le réseau ([08](../08-TrueNAS/README.md)) |
| 4. Contrôle | toutes les 15 min | Chaque machine envoie le résultat de sa dernière sauvegarde à Zabbix et à Loki : alerte si échec ou si plus de 26 h |

## 2. La sécurité des sauvegardes

| Protection | Pourquoi |
|---|---|
| **BitLocker XTS-AES 256** sur `C:` et `S:` de SRV-VEEAM | Un disque volé ou une VM copiée ne peuvent pas être lus |
| **Clés de récupération dans l'AD** (GPO) | Si le serveur ne démarre plus, la DSI peut toujours déchiffrer |
| **Chiffrement SMB** sur le partage | Les sauvegardes ne circulent jamais en clair |
| **Droits limités** | Chaque contrôleur n'écrit qu'avec son compte machine ; chaque poste n'écrit **que dans son propre dossier** |
| **Snapshots sur le TrueNAS** | Même si un rançongiciel chiffre `S:` et que la copie miroir le recopie, les versions saines restent sur le TrueNAS |

## 3. Le test de restauration

Le 26/11/2026, un fichier a été supprimé du partage `Z:`, puis restauré avec **Veeam → File Level Restore** :

- fichier retrouvé **intact** (taille, date, contenu) ;
- durée totale : **2 min 24 s**.

La procédure complète est dans le [PRA](../../annexes/Procedure_PRA.md), scénario A.

## 4. Incident réel du 03/12/2026 : panne de SRV-VEEAM

SRV-VEEAM ne démarrait plus et tournait en boucle sur « Réparation automatique ».

| Étape | Ce qui s'est passé |
|---|---|
| **Cause** | La configuration de démarrage de Windows désignait le disque par `locate=` (« cherche-le au démarrage ») au lieu de la partition elle-même. Une fois le disque chiffré par BitLocker, Windows ne le trouvait plus. |
| **Pourquoi c'était bloquant** | La réparation automatique ne pouvait pas lire le disque chiffré. |
| **Solution** | Clé de récupération retrouvée **dans l'AD** (grâce à la GPO BitLocker), disque déverrouillé, démarrage pointé sur la bonne partition. |
| **Résultat** | Serveur relancé, sauvegardes de SRV-AD et SRV-AD2 relancées avec succès. |
| **Prévention** | `srv-veeam-bitlocker.ps1` corrige maintenant ce réglage **avant** de chiffrer ; une alerte Grafana se déclenche si SRV-VEEAM n'envoie plus rien. |
| **Leçon** | La panne a duré 6 jours sans être vue : la supervision existait, mais personne ne recevait ses alertes. |

## 5. Mise en place, étape par étape

**Étape 1 – Préparer le serveur de sauvegarde.** SRV-VEEAM (`10.2.1.53`) est un Windows Server 2025 avec un disque dédié `S:`. Le partage `\\SRV-VEEAM\Sauvegardes` reçoit les sauvegardes. Ses droits sont construits pour que chaque machine puisse écrire dans son propre dossier, sans pouvoir lire ni effacer celui des autres.

**Étape 2 – Installer Veeam Agent.** `srv-setup.ps1` installe Veeam Agent for Microsoft Windows 6.0 sur les contrôleurs de domaine, après avoir vérifié l'empreinte et la signature du programme d'installation, ainsi que l'agent invité Proxmox.

**Étape 3 – Programmer la sauvegarde.** Chaque nuit à 0 h 30, Veeam Agent sauvegarde SRV-AD et SRV-AD2 dans le partage. Il garde 14 points de restauration : on peut revenir à n'importe lequel des 14 derniers jours.

**Étape 4 – Chiffrer le serveur.** `srv-veeam-bitlocker.ps1` vérifie d'abord que le démarrage de Windows pointe bien sur sa partition (la cause de la panne du 03/12/2026), puis chiffre `C:` et `S:` avec BitLocker. La clé de récupération est enregistrée dans l'AD.

**Étape 5 – Recopier sur le TrueNAS.** `srv-veeam-copie-truenas.ps1` programme une copie nocturne du dossier de sauvegarde vers le partage chiffré du TrueNAS : c'est la copie sur un second support de la règle 3-2-1.

**Étape 6 – Superviser.** `veeam-status.ps1` envoie toutes les 15 minutes l'état des sauvegardes à Zabbix et à Loki ; `zabbix-veeam.py` crée dans Zabbix les éléments et les déclencheurs correspondants. Une sauvegarde en échec ou en retard apparaît dans Zabbix et dans le bandeau d'alertes de Grafana.

**Étape 7 – Tester la restauration.** Un fichier a été supprimé puis restauré avec Veeam : il est revenu en 2 min 24.

Veeam Agent est aussi installé sur POSTE-1 et POSTE-2, qui disposent chacun de leur dossier dans le partage.

**Comment vérifier :** dans Veeam Agent, la dernière sauvegarde est « Success » ; dans Grafana, le tableau des sauvegardes est vert.

---

## 📸 Preuves

> Toutes les captures sont aussi rassemblées sur une seule page : [captures/README.md](captures/README.md).

### Restauration d'un fichier avec Veeam
![Restauration Veeam](captures/veeam_restauration_01.png)
*Le Backup Browser de Veeam : on choisit la date, on navigue jusqu'au fichier, clic droit → Restore.*

### Les sauvegardes dans Grafana
![Sauvegardes Veeam dans Grafana](captures/grafana_veeam_01.jpg)
*Résultat de la dernière sauvegarde, âge, nombre de points, espace libre du dépôt, état de la copie TrueNAS. Capture du 26/11/2026, prise juste après la première sauvegarde de SRV-AD : SRV-AD2 n'avait pas encore été sauvegardé, et les agents Zabbix Windows n'étaient pas installés. Les deux sont réglés depuis le 03/12/2026.*

## 📂 Scripts

| Script | Rôle |
|---|---|
| [`srv-setup.ps1`](scripts/srv-setup.ps1) | Installe Veeam Agent (empreinte et signature vérifiées) et l'agent Proxmox, déployé par GPO |
| [`srv-veeam-bitlocker.ps1`](scripts/srv-veeam-bitlocker.ps1) | Corrige le démarrage, puis chiffre `C:` et `S:` en BitLocker ; clés envoyées dans l'AD |
| [`srv-veeam-copie-truenas.ps1`](scripts/srv-veeam-copie-truenas.ps1) | Tâche de copie nocturne vers le TrueNAS |
| [`veeam-status.ps1`](scripts/veeam-status.ps1) | Envoie l'état des sauvegardes à Zabbix et à Loki toutes les 15 min |
| [`zabbix-veeam.py`](scripts/zabbix-veeam.py) | Crée dans Zabbix les éléments et les déclencheurs Veeam |
