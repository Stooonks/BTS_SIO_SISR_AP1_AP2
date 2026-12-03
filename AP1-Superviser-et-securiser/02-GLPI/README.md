# 02 – GLPI : connaître son parc et gérer les incidents

[⬅ Retour à l'AP1](../README.md)

> **En une phrase :** GLPI est **le registre de tout le matériel** de l'entreprise et **le guichet** où les salariés déclarent leurs problèmes (les « tickets »), qui arrivent automatiquement au bon service.

| | |
|---|---|
| **Serveur** | **SRV-GLPI** – Debian 13 – `10.2.1.50` / `192.168.100.208` |
| **Logiciel** | GLPI **12.0.2**, Apache (HTTPS), base MariaDB |
| **Accès** | `https://192.168.100.208` |
| **Contenu au 03/12/2026** | 9 ordinateurs, 2 matériels réseau, 34 utilisateurs, 5 tickets, 21 catégories, 6 lieux, 9 groupes |

---

## 1. Comment ça marche

```mermaid
flowchart LR
    U["👤 Salarié"] -- "1. ouvre un ticket<br/>catégorie « Réseau »" --> G["GLPI"]
    AD["Active Directory<br/>10.2.1.10"] -- "LDAP : comptes<br/>et mots de passe" --> G
    G -- "2. la catégorie désigne<br/>le groupe responsable" --> T["👨‍🔧 Groupe<br/>Réseau & Système"]
    T -- "3. résout et clôture" --> U
```

1. Le salarié se connecte avec son compte Windows (grâce au lien **LDAP** vers l'AD).
2. Il choisit une **catégorie** : chaque catégorie est rattachée à un groupe de techniciens, donc le ticket **arrive tout seul au bon service**.
3. Le **lieu** du ticket est rempli automatiquement, d'après l'utilisateur ou le matériel concerné (2 règles).

## 2. Ce qui a été configuré

| Élément | Détail |
|---|---|
| **21 catégories** adaptées à RedOne | Création de compte AD, Réinitialisation de mot de passe, Alerte antivirus (ClamAV), Alerte supervision / SIEM, **Suspicion de fuite de données**, VPN nomade, Application métier (BDMED, BDPHARMA)… |
| **9 groupes** | les services de RedOne : DSI, Réseau & Système, Commercial, Labo-Recherche, Visiteurs médicaux… |
| **6 lieux** | les emplacements du site pilote |
| **Annuaire LDAP** | « AD RedOne », serveur `10.2.1.10` |
| **Sécurité** | HTTPS avec un certificat signé par l'autorité interne `RedOne-AC-Racine` ; dossiers de configuration et de données **hors** de la racine web ; **réauthentification** demandée pour les zones sensibles |
| **Sauvegarde** | chaque nuit à 1 h 30 : base de données + configuration + images et plugins, gardée 7 jours (`glpi-backup.sh`) |
| **Protection du serveur** | pare-feu nftables (tout refusé sauf le nécessaire), agents Zabbix et Wazuh, antivirus ClamAV |

## 3. Mise en place, étape par étape

GLPI a été installé sur un serveur Debian dédié, SRV-GLPI (`10.2.1.50`, et `192.168.100.208` côté salle pour l'administration).

**Étape 1 – Installer GLPI.** Le script `install.sh` installe tout ce dont GLPI a besoin : la base de données MariaDB avec un compte dédié, le serveur web Apache et PHP, puis GLPI 12.0.2. Apache est configuré pour ne publier que le dossier `/public` de GLPI : les fichiers de configuration et les données ne sont jamais accessibles depuis le navigateur. Le script applique aussi le durcissement recommandé et programme les tâches automatiques de GLPI.

**Étape 2 – Passer en HTTPS.** Le site est servi en HTTPS avec un certificat signé par l'autorité de certification de l'AD (voir [09](../09-Pare-feux-et-certificats/README.md)) : le navigateur des postes du domaine l'accepte sans avertissement.

**Étape 3 – Relier GLPI à l'Active Directory.** `config.sql` déclare l'annuaire « AD RedOne » (`10.2.1.10`) en LDAP. Un salarié se connecte à GLPI avec son identifiant et son mot de passe Windows : GLPI demande à l'AD si le mot de passe est bon et crée le compte à la première connexion. Aucun mot de passe n'est stocké dans GLPI.

**Étape 4 – Créer le référentiel RedOne.** `referentiel.sql` crée les 6 lieux, les 9 groupes de techniciens et les 21 catégories de tickets, ainsi que les règles d'attribution : quand un ticket est créé dans une catégorie, il est envoyé automatiquement au groupe qui la traite (par exemple, une demande de développement part au service Développement).

**Étape 5 – Renseigner le parc.** Les 9 ordinateurs et les 2 matériels réseau de l'infrastructure ont été enregistrés, avec leur lieu.

**Étape 6 – Protéger l'administration.** La réauthentification est demandée pour les zones sensibles de l'administration de GLPI. `gw-admin.sh` limite l'accès d'administration au seul poste `192.168.100.141`.

**Étape 7 – Sauvegarder.** `glpi-backup.sh` sauvegarde chaque nuit la base de données, la configuration, les documents, les images et les plugins, avec des droits réservés à root, et garde 7 jours d'historique.

**Comment vérifier :** se connecter avec un compte du domaine, créer un ticket dans une catégorie, et constater qu'il est attribué automatiquement au bon groupe.

---

## 📸 Preuves

> Toutes les captures sont aussi rassemblées sur une seule page : [captures/README.md](captures/README.md).

### Page de connexion
![Connexion GLPI](captures/glpi_01_connexion.jpg)
*Les salariés se connectent avec leur compte Active Directory.*

### Tableau de bord
![Tableau de bord GLPI](captures/glpi_02_tableau_de_bord.jpg)
*Vue d'ensemble : tickets ouverts, matériel, statistiques.*

### Tickets attribués automatiquement
![Tickets attribués automatiquement](captures/glpi_03_tickets_attribution_auto.jpg)
*Chaque ticket a été attribué au bon groupe sans intervention humaine, grâce à sa catégorie.*

### Exemple : un ticket arrivé au service Développement
![Ticket attribué au Développement](captures/glpi_04_ticket_attribue_developpement.jpg)

### Le parc d'ordinateurs
![Parc d'ordinateurs](captures/glpi_05_parc_ordinateurs.jpg)
*Serveurs et postes de l'infrastructure RedOne.*

### Les matériels réseau
![Matériels réseau](captures/glpi_06_materiels_reseau.jpg)
*Le pfSense et le routeur Cisco R-REDONE.*

### Les catégories de tickets
![Catégories ITIL](captures/glpi_07_categories_itil.jpg)

### Les lieux
![Lieux](captures/glpi_08_lieux.jpg)

### Réauthentification pour les zones sensibles
![Zone sensible](captures/glpi_09_zone_sensible_reauthentification.jpg)
*Même connecté, il faut retaper son mot de passe pour toucher aux réglages sensibles : un PC laissé ouvert ne suffit pas à tout modifier.*

## 📂 Scripts

| Script | Rôle |
|---|---|
| [`install.sh`](scripts/install.sh) | Installe GLPI 12.0.2 : base de données, Apache sur `/public`, durcissement, tâches automatiques |
| [`config.sql`](scripts/config.sql) | Annuaire LDAP vers l'Active Directory |
| [`referentiel.sql`](scripts/referentiel.sql) | Lieux, groupes, catégories et règles propres à RedOne |
| [`glpi-backup.sh`](scripts/glpi-backup.sh) | Sauvegarde nocturne (base, configuration, images, plugins), 7 jours |
| [`gw-admin.sh`](scripts/gw-admin.sh) | Passerelle d'administration restreinte : seul le poste `192.168.100.141` peut la traverser vers le VLAN 200 |
