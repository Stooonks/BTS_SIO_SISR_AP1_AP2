# 08 – TrueNAS : la deuxième copie, chiffrée et protégée

[⬅ Retour à l'AP1](../README.md)

> **En une phrase :** le TrueNAS est un **serveur de stockage** qui reçoit chaque nuit une **copie de toutes les sauvegardes**. Elle est chiffrée, et des **snapshots** la protègent même contre un rançongiciel.

| | |
|---|---|
| **Machine** | **TrueNAS** (VM 205) – TrueNAS **25.10.1** – `10.2.1.7` |
| **Stockage** | pool ZFS `Data`, dataset **`sauvegardes-veeam-chiffre`** (environ 20 Go utilisés, 39 Go libres) |
| **Partage** | SMB `copie-veeam`, **chiffrement obligatoire**, compte dédié `svc-sauvegarde` |
| **Supervision** | ping Zabbix + alerte Grafana « Serveur injoignable » ; état de la copie remonté par SRV-VEEAM |

---

## 1. Comment ça marche

```mermaid
flowchart LR
    V["SRV-VEEAM<br/>S:\Sauvegardes"] -- "4 h 00 : copie miroir (robocopy)<br/>SMB chiffré · compte svc-sauvegarde" --> D
    subgraph NAS["TrueNAS 10.2.1.7"]
        D["📁 Data/sauvegardes-veeam-chiffre<br/>🔒 AES-256-GCM"]
        S1["📸 auto-…_05-00<br/>J-1"]
        S2["📸 J-2"]
        S3["📸 … J-7"]
        D -- "5 h 00 : snapshot<br/>gardé 7 jours" --> S1
    end
```

## 2. Ce qui protège la copie

| Protection | Contre quoi |
|---|---|
| **Dataset chiffré AES-256-GCM** | Le vol du disque ou de la VM : les données sont illisibles |
| **SMB chiffré obligatoire** | L'espionnage du réseau pendant la copie |
| **Compte dédié** `svc-sauvegarde`, limité à ce seul partage, inconnu des serveurs de production | Un attaquant qui prend le contrôle d'un serveur ne connaît pas ce compte |
| **Snapshots quotidiens gardés 7 jours** *(depuis le 03/12/2026)* | **Le rançongiciel** : la copie miroir recopierait des fichiers chiffrés, mais les snapshots des jours d'avant restent intacts |

> 💡 **Pourquoi les snapshots étaient indispensables :** la copie de 4 h est un **miroir** (`robocopy /MIR`). Si un rançongiciel chiffrait `S:` sur SRV-VEEAM, le miroir recopierait fidèlement les fichiers chiffrés sur le TrueNAS, et la « dernière copie de secours » serait perdue elle aussi. Les snapshots corrigent ce point faible.

## 3. Mise en place, étape par étape

**Étape 1 – Installer TrueNAS.** TrueNAS 25.10 tourne dans une VM (`10.2.1.7`), avec un pool de stockage `Data` au format ZFS.

**Étape 2 – Créer un espace chiffré.** `truenas-chiffrement.py` crée le jeu de données `Data/sauvegardes-veeam-chiffre`, chiffré en AES-256-GCM : si les disques étaient volés, les sauvegardes resteraient illisibles. Il impose aussi le chiffrement des échanges SMB.

**Étape 3 – Partager l'espace.** `truenas-smb.py` crée le partage SMB `copie-veeam` et un compte de service réservé à SRV-VEEAM : seul le serveur de sauvegarde peut y écrire.

**Étape 4 – Programmer les snapshots.** Une tâche de snapshot prend chaque jour à 5 h, après la copie de la nuit, une photo figée du jeu de données, gardée 7 jours. Un snapshot ne peut pas être modifié depuis le réseau : même si un rançongiciel chiffrait la copie, les versions saines resteraient disponibles.

**Comment vérifier :** dans *Storage → Snapshots*, un snapshot apparaît chaque matin ; le partage `copie-veeam` contient la copie de la nuit.

## 📂 Scripts

| Script | Rôle |
|---|---|
| [`truenas-smb.py`](scripts/truenas-smb.py) | Crée le partage SMB `copie-veeam` et le compte de service |
| [`truenas-chiffrement.py`](scripts/truenas-chiffrement.py) | Crée le dataset chiffré AES-256-GCM et impose le chiffrement SMB |
