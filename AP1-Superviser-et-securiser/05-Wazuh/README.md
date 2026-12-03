# 05 – Wazuh : détecter les attaques… et les bloquer

[⬅ Retour à l'AP1](../README.md)

> **En une phrase :** Wazuh est un **SIEM** : il lit **les journaux de sécurité de toutes les machines**, les compare à des milliers de règles et **lève une alerte** quand il reconnaît une attaque. Pour une attaque par force brute, il va jusqu'à **bloquer automatiquement l'attaquant**.

| | |
|---|---|
| **Serveur** | **SRV-WAZUH** – Debian 13 – `10.2.1.51` / `192.168.100.209` |
| **Logiciel** | Wazuh **4.14.10** « tout-en-un » : manager (analyse), indexer (stockage), dashboard (interface) |
| **Accès** | `https://192.168.100.209` |
| **Agents** | **9 machines** surveillées, toutes « Active » le 03/12/2026 |

---

## 1. Comment ça marche

```mermaid
flowchart LR
    subgraph AG["9 agents"]
        W["Windows (groupes)<br/>windows-ad : SRV-AD, SRV-AD2<br/>windows-membres : SRV-VEEAM, POSTE-1, POSTE-2"]
        L["Linux<br/>SRV-GLPI, SRV-SUPERVISION, SRV-ZABBIX"]
    end
    R["Routeur R-REDONE"]
    M["🛡️ SRV-WAZUH<br/>manager + indexer + dashboard"]
    W -- "journaux (1514)" --> M
    L -- "journaux (1514)" --> M
    R -- "syslog (514)<br/>seul 192.168.100.212 accepté" --> M
    M -- "force brute SSH détectée<br/>→ ordre de blocage" --> L
    M -- "alertes niveau ≥ 3" --> G["Grafana / Loki"]
```

**Ce que lit chaque groupe :**
- **windows-ad** (contrôleurs) : journal *Sécurité*, *Directory Service*, *Defender* ; surveillance des GPO (`SYSVOL\Policies`) et des clés de registre de démarrage automatique ;
- **windows-membres** (SRV-VEEAM et postes) : *Sécurité*, *Système* (erreurs), *Defender*, *Veeam Agent* ; surveillance de `C:\Scripts` et des clés de démarrage automatique ;
- **linux-serveurs** : journal système (journald), journaux Apache de GLPI ; surveillance de `/etc/ssh`, `/etc/passwd`, `/etc/shadow`, sudoers, et de la zone de données de santé `/srv/redone`.

## 2. Les règles propres à RedOne

En plus des milliers de règles fournies, 11 règles ont été écrites pour RedOne ([`local_rules.xml`](scripts/local_rules.xml)) :

| Règle | Niveau | Ce qu'elle détecte |
|---|---|---|
| 100100 | 12 | Une **donnée de santé modifiée** dans `/srv/redone` |
| 100101 | 12 | Une **donnée de santé supprimée** |
| 100102 | 10 | Un nouveau fichier dans la zone de données sensibles |
| 100110 | 10 | Un **compte créé dans l'Active Directory** |
| 100120 | 12 | Une **attaque par force brute sur le routeur** (connexions bloquées) |
| 100121 | 3 | Fin du blocage sur le routeur |
| 100122 | 8 | La **configuration du routeur a été modifiée** |
| 100123 | 7 | Un visiteur a tenté d'accéder au réseau interne (bloqué) |
| 100124 | 10 | 10 tentatives d'un visiteur en 1 min : **balayage probable** |
| 100125 | 10 | Un appareil non autorisé branché sur le routeur |
| 100001 | 5 | Règle de test (échec SSH simulé) |

## 3. La réponse active : bloquer automatiquement

Quand Wazuh détecte une **attaque par force brute SSH** (règles 5712, 5720 et 5763), il ordonne au serveur visé d'exécuter `redone-nft-drop`, qui ajoute l'IP de l'attaquant dans le pare-feu **pendant 10 minutes**.

```
12 tentatives SSH depuis 10.2.1.52 vers SRV-GLPI
13:16:06  Wazuh 5712 « brute force » (niveau 10)
13:16:06  SRV-GLPI : redone-nft-drop : 10.2.1.52 bloquée pour 10 min
          ping et SSH depuis l'attaquant → 100 % de perte ; les autres machines ne sont pas touchées
```

## 4. Les scénarios testés

| Attaque simulée | Alerte obtenue |
|---|---|
| 10 connexions SSH avec un compte inexistant | 5712 « brute force » (niveau 10), IP source identifiée, **IP bloquée** |
| Modification d'un fichier de données de santé | 100100 « donnée sensible modifiée » (niveau 12) |
| Force brute puis création d'un compte | **40501** « attaque suivie d'un ajout d'utilisateur » (**niveau 15**, le maximum) |
| 8 mots de passe faux sur l'AD | 60204 « échecs de connexion Windows multiples » (niveau 10) |
| Création d'un compte dans l'AD | 100110, règle RedOne (niveau 10) |
| Audit de conformité CIS | score passé de **44 % à 53 %** après durcissement |

## 5. Sécurité et RGPD

- Conservation des alertes : **180 jours**, puis suppression automatique (politique `redone-retention` de l'indexer). C'est la durée recommandée par la CNIL pour les journaux de sécurité.
- **Minimisation** : pour les fichiers de santé, Wazuh garde l'empreinte, les droits et l'auteur du changement, mais **ne copie pas le contenu** dans ses alertes.
- **Enrôlement par mot de passe** : un agent inconnu ne peut pas s'inscrire tout seul auprès du manager.

## 6. Mise en place, étape par étape

Wazuh a été installé sur un serveur Debian dédié, SRV-WAZUH (`10.2.1.51`, et `192.168.100.209` côté salle).

**Étape 1 – Installer Wazuh.** Wazuh 4.14 est installé « tout-en-un » : le gestionnaire (qui analyse), l'indexeur (qui stocke les alertes) et le tableau de bord web (en HTTPS). `wazuh-harden.sh` complète la configuration et le durcissement du gestionnaire ; l'inscription d'un nouvel agent exige un mot de passe, pour qu'aucune machine inconnue ne puisse s'enregistrer.

**Étape 2 – Installer les agents.** Sur Linux, l'agent est installé depuis le dépôt officiel de Wazuh. Sur Windows, `wazuh-agent-win.ps1` (déposé dans NETLOGON) installe l'agent et l'inscrit. 9 machines envoient ainsi leurs journaux de sécurité.

**Étape 3 – Donner à chaque type de machine sa surveillance.** `agent-groups.sh` crée des groupes d'agents : `windows-ad` (contrôleurs de domaine), `windows-membres` (serveur de sauvegarde et postes) et `linux-serveurs`. Chaque groupe reçoit la liste des journaux à lire et des fichiers à surveiller : journaux de sécurité Windows, Defender et Veeam d'un côté ; journaux système, ClamAV et dossiers sensibles de l'autre.

**Étape 4 – Écrire les règles RedOne.** `local_rules.xml` contient les 11 règles propres à RedOne, par exemple la modification d'un fichier de santé ou une attaque sur le routeur.

**Étape 5 – Activer la réponse active.** `wazuh-active-response.sh` installe le script `redone-nft-drop` : quand une attaque par force brute SSH est détectée, l'adresse de l'attaquant est bloquée 10 minutes dans le pare-feu nftables de la machine visée.

**Étape 6 – Activer l'audit Windows.** `ad-wtests.ps1` et `ad-wtests2.ps1` activent l'audit des connexions et des modifications de comptes sur les contrôleurs, puis rejouent des événements de test pour vérifier qu'ils remontent.

**Étape 7 – Durcir et appliquer le RGPD.** `cis-harden.sh` applique une partie des recommandations CIS (score passé de 44 % à 53 %). `wazuh-rgpd.sh` limite la conservation des alertes à 180 jours et fait surveiller les fichiers de santé **sans copier leur contenu**.

**Étape 8 – Afficher dans Grafana.** Les alertes sont envoyées en syslog à Loki ; `wazuh-backfill.py` y a rejoué l'historique, pour que Grafana affiche aussi les alertes passées.

**Comment vérifier :** dans *Agents*, les 9 agents sont « Active » ; une suite de mauvais mots de passe en SSH déclenche une alerte de niveau 10 et le blocage de l'adresse.

---

## 📸 Preuves

> Toutes les captures sont aussi rassemblées sur une seule page : [captures/README.md](captures/README.md).

### Vue d'ensemble de Wazuh
![Vue d'ensemble Wazuh](captures/wazuh_01_vue_ensemble.jpg)

### Les agents
![Agents Wazuh](captures/wazuh_02_agents.jpg)
*Capture du 26/11/2026 : 2 agents à cette date. Depuis le 03/12/2026, 9 agents sont actifs (tous les serveurs et les deux postes).*

### Alertes de niveau 10 (attaques probables)
![Alertes niveau 10](captures/wazuh_03_alertes_niveau10.jpg)

### Alerte critique de niveau 15
![Alerte niveau 15](captures/wazuh_04_alerte_critique_niveau15.jpg)
*Une force brute suivie d'une création de compte : le scénario typique d'un attaquant qui a réussi à entrer et s'installe. C'est le niveau le plus grave.*

### Surveillance de l'intégrité des fichiers (FIM)
![Intégrité des fichiers](captures/wazuh_05_integrite_fichiers.jpg)

### Conformité CIS de SRV-AD
![Conformité CIS](captures/wazuh_06_conformite_cis_srv-ad.jpg)

### Correspondance MITRE ATT&CK
![MITRE ATT&CK](captures/wazuh_07_mitre_attack.jpg)
*Chaque alerte est rangée dans une technique d'attaque connue : on sait tout de suite à quel type d'attaque on a affaire.*

### Les alertes Wazuh dans Grafana
![Wazuh dans Grafana](captures/grafana_soc_04_wazuh.jpg)

### Les règles les plus déclenchées
![Règles Wazuh dans Grafana](captures/grafana_soc_05_wazuh_regles.jpg)

## 📂 Scripts

| Script | Rôle |
|---|---|
| [`wazuh-harden.sh`](scripts/wazuh-harden.sh) | Configuration et durcissement du manager |
| [`agent-groups.sh`](scripts/agent-groups.sh) | Groupes d'agents et ce que chacun surveille |
| [`local_rules.xml`](scripts/local_rules.xml) | Les 11 règles RedOne |
| [`wazuh-active-response.sh`](scripts/wazuh-active-response.sh) · [`redone-nft-drop`](scripts/redone-nft-drop) | Réponse active : blocage de l'attaquant |
| [`wazuh-agent-win.ps1`](scripts/wazuh-agent-win.ps1) | Installe l'agent sur une machine Windows (déposé dans NETLOGON) |
| [`cis-harden.sh`](scripts/cis-harden.sh) | Durcissement CIS (score 44 % → 53 %) |
| [`wazuh-rgpd.sh`](scripts/wazuh-rgpd.sh) | Conservation 180 jours et minimisation du FIM |
| [`wazuh-backfill.py`](scripts/wazuh-backfill.py) | Rejoue l'historique des alertes dans Loki |
| [`ad-wtests.ps1`](scripts/ad-wtests.ps1) · [`ad-wtests2.ps1`](scripts/ad-wtests2.ps1) | Active l'audit Windows et rejoue les attaques de test sur l'AD |
