# 01 – Active Directory : qui a le droit de faire quoi

[⬅ Retour à l'AP1](../README.md)

> **En une phrase :** l'Active Directory est **l'annuaire de l'entreprise**. Il connaît chaque salarié, chaque ordinateur, et décide qui peut ouvrir une session et qui peut lire quel dossier.

| | |
|---|---|
| **Serveurs** | **SRV-AD** (nom Windows `REDONE`, `10.2.1.10`) et **SRV-AD2** (`10.2.1.9`), Windows Server 2022 |
| **Domaine** | `RedOne.local` (nom court NetBIOS : `REDONE0`), niveau fonctionnel Windows Server 2016 |
| **Rôles** | Annuaire (AD DS), DNS, autorité de certification `RedOne-AC-Racine` (AD CS, sur SRV-AD) |
| **Contenu** | 26 comptes actifs, 13 groupes globaux, 26 groupes domaine local, 13 GPO |

---

## 1. Comment les droits sont donnés : la méthode AGDLP

On ne donne **jamais** un droit directement à une personne. On passe toujours par deux groupes :

```mermaid
flowchart LR
    U["👤 Compte<br/>m.dupont"] --> GG["Groupe global<br/>GG_Labo-Recherche<br/><i>= son métier</i>"]
    GG --> DL["Groupe domaine local<br/>DL_Labo-Recherche_RW<br/><i>= le droit</i>"]
    DL --> P["📁 Dossier<br/>Z:\Labo-Recherche<br/>lecture + écriture"]
```

**Pourquoi c'est mieux :** quand quelqu'un change de service, on change **un seul** groupe et tous ses droits suivent. Et pour savoir qui a accès à un dossier, il suffit de regarder un seul groupe.

- 13 groupes **GG_** (un par service, plus `GG_Tous-Employes`) ;
- 26 groupes **DL_**, en général deux par dossier : `_R` (lecture) et `_RW` (lecture et écriture).

## 2. Le partage de fichiers (lecteur Z:)

| Élément | Réglage | Pourquoi |
|---|---|---|
| Partage | `\\REDONE\Partages`, monté en **Z:** par la GPO *RedOne - Lecteur Z Partages* | Chacun retrouve ses documents sur n'importe quel poste |
| **Énumération basée sur l'accès** | activée | Un salarié **ne voit même pas** les dossiers auxquels il n'a pas droit |
| **Chiffrement SMB** | activé | Les fichiers ne circulent jamais en clair sur le réseau |
| Accès strict | la Direction ne lit plus les dossiers des autres services (`ad-strict.ps1`) | Principe du « besoin d'en connaître » |

## 3. Les GPO appliquées (13)

| GPO | Ce qu'elle fait |
|---|---|
| *Default Domain Policy* | **Mots de passe de 12 caractères** avec complexité ; compte **bloqué après 10 échecs** pendant 15 min (recommandation CNIL) |
| *changement de session* | Verrouille la session après **15 min** d'inactivité |
| *RedOne - Information des utilisateurs (RGPD)* | Message légal affiché **avant chaque ouverture de session** |
| *RedOne - Lecteur Z Partages* | Connecte le lecteur Z: |
| *RedOne - Fond d'écran Admin / Commercial / RH / Tech* | Un fond d'écran par métier, appliqué selon le groupe de l'utilisateur |
| *RedOne - Pare-feu Windows* | Pare-feu actif sur toutes les machines, entrées bloquées par défaut (voir [09](../09-Pare-feux-et-certificats/README.md)) |
| *RedOne - Exclusions antivirus* | Defender n'analyse pas les dossiers Veeam, Wazuh et Zabbix, pour ne pas ralentir les sauvegardes |
| *RedOne - BitLocker (clés de récupération dans l'AD)* | Toute clé de chiffrement BitLocker est **automatiquement enregistrée dans l'AD** |
| *RedOne - Installation agents serveurs (SRV-AD2)* | Installe l'agent invité Proxmox et Veeam Agent sur SRV-AD2 |

> 💡 **Exemple réel (03/12/2026) :** SRV-VEEAM ne redémarrait plus et son disque était chiffré. Grâce à la GPO BitLocker, la clé de récupération était dans l'AD : le serveur a pu être réparé. Une GPO qui a l'air administrative a **sauvé le serveur de sauvegarde**.

## 4. Les deux contrôleurs de domaine

| | SRV-AD (`REDONE`) | SRV-AD2 |
|---|---|---|
| Adresse | `10.2.1.10` | `10.2.1.9` |
| Rôles FSMO (rôles « chef ») | les 5 | aucun |
| DNS | oui (zones `RedOne.local` et inverse `1.2.10.in-addr.arpa`) | oui (répliqué) |
| Redirecteurs DNS (pour Internet) | `10.2.1.1` (pfSense), `8.8.8.8` | idem |

Les postes ont les **deux** DNS : si SRV-AD tombe, les utilisateurs continuent à se connecter grâce à SRV-AD2.

> ℹ️ Toutes les machines du VLAN 200 ont une **adresse IP fixe** (serveurs et postes) ; aucune ne dépend d’un DHCP. Le rôle DHCP est installé sur SRV-AD mais n'a aucune étendue.

## 5. Mise en place, étape par étape

Le contrôleur de domaine SRV-AD (nom Windows `REDONE`) existait au départ, avec un annuaire presque vide. Le travail a consisté à organiser l'annuaire, à ranger les droits, à imposer les règles de sécurité à tous les postes et à ajouter un second contrôleur.

**Étape 1 – Organiser l'annuaire.** Le script `ad-roles.ps1` crée une unité d'organisation (OU) par service, puis, pour chaque service, un groupe global `GG_` qui représente le métier et des groupes domaine local `DL_` qui représentent un droit précis (lecture ou modification d'un dossier). Chaque salarié est placé dans le groupe global de son service. On obtient 26 comptes actifs, 13 groupes globaux et 26 groupes domaine local.

**Étape 2 – Créer le partage de fichiers.** `ad-partage.ps1` crée l'arborescence `C:\Partages`, avec un dossier par service, et ne donne les droits NTFS qu'aux groupes `DL_` : aucun droit n'est donné directement à une personne. `ad-smb.ps1` publie le partage, active l'**énumération basée sur l'accès** (un salarié ne voit que les dossiers auxquels il a droit) et le **chiffrement SMB** (les fichiers sont chiffrés pendant le transfert). `ad-strict.ps1` retire les droits hérités inutiles : même la Direction ne lit plus les dossiers des autres services. `ad-docs.ps1` dépose des documents de démonstration, comme la charte informatique.

**Étape 3 – Monter le lecteur Z: automatiquement.** La GPO créée par `ad-gpo.ps1` connecte le partage sur la lettre Z: à chaque ouverture de session : l'utilisateur n'a rien à faire.

**Étape 4 – Imposer les règles de sécurité par GPO.** `ad-rgpd.ps1` règle la politique de mots de passe (12 caractères minimum, comme le recommande la CNIL), le blocage du compte après 10 erreurs, le verrouillage de la session après 15 minutes d'inactivité, le message légal affiché avant la connexion et le masquage du dernier utilisateur connecté. `ad-gpo-bitlocker.ps1` oblige chaque machine chiffrée par BitLocker à enregistrer sa clé de récupération dans l'AD. `ad-wallpapers.ps1` et `ad-gpo-wallpaper.ps1` affichent un fond d'écran propre à chaque métier, grâce à un filtrage par groupe.

**Étape 5 – Ajouter le second contrôleur de domaine.** SRV-AD2 (`10.2.1.9`) a été promu contrôleur du domaine `RedOne.local`, avec le rôle DNS. Les deux contrôleurs se recopient l'annuaire en permanence (réplication) : si l'un s'arrête, l'autre continue d'authentifier les utilisateurs.

**Étape 6 – Joindre les postes au domaine.** POSTE-1 et POSTE-2 ont été joints au domaine, dont un par jonction hors ligne (`djoin`), puis rangés dans leur OU pour recevoir les GPO.

**Comment vérifier :** sur un poste, `gpresult /r` liste les GPO appliquées ; une connexion avec un compte de chaque service montre que chacun ne voit que son dossier sur Z: ; `dcdiag` sur les contrôleurs ne doit signaler aucune erreur.

---

## 📸 Preuves

> Toutes les captures sont aussi rassemblées sur une seule page : [captures/README.md](captures/README.md).

### Fond d'écran par métier – Direction / DSI
![Fond d'écran Direction / DSI](captures/gpo_fond_admin.jpg)
*La GPO détecte que l'utilisateur est dans `GG_Direction-DSI` et applique ce fond.*

### Fond d'écran par métier – Service commercial
![Fond d'écran Commercial](captures/gpo_fond_commercial.jpg)

### Fond d'écran par métier – Ressources humaines
![Fond d'écran RH](captures/gpo_fond_rh.jpg)

### Fond d'écran par métier – Service technique
![Fond d'écran Technique](captures/gpo_fond_tech.jpg)
*Même machine, utilisateur différent : le fond change tout seul. C'est la preuve visuelle que les GPO filtrées par groupe fonctionnent.*

## 📂 Scripts

| Script | Rôle |
|---|---|
| [`ad-roles.ps1`](scripts/ad-roles.ps1) | Crée les OU et les groupes GG_ / DL_ (AGDLP) |
| [`ad-partage.ps1`](scripts/ad-partage.ps1) | Crée l'arborescence `C:\Partages` et ses droits NTFS |
| [`ad-smb.ps1`](scripts/ad-smb.ps1) | Crée le partage, active l'énumération basée sur l'accès et le chiffrement SMB |
| [`ad-strict.ps1`](scripts/ad-strict.ps1) | Accès strict : chaque service ne voit que ses dossiers |
| [`ad-docs.ps1`](scripts/ad-docs.ps1) | Dépose les documents de démonstration (charte informatique…) |
| [`ad-gpo.ps1`](scripts/ad-gpo.ps1) | GPO du lecteur Z: |
| [`ad-wallpapers.ps1`](scripts/ad-wallpapers.ps1) · [`ad-gpo-wallpaper.ps1`](scripts/ad-gpo-wallpaper.ps1) | Génère les fonds d'écran et les GPO filtrées par groupe |
| [`ad-rgpd.ps1`](scripts/ad-rgpd.ps1) | Mots de passe, verrouillage, message légal, dernier utilisateur masqué |
| [`ad-gpo-bitlocker.ps1`](scripts/ad-gpo-bitlocker.ps1) | GPO qui enregistre les clés BitLocker dans l'AD |
