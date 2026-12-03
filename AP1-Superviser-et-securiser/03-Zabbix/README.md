# 03 – Zabbix : savoir à chaque instant si les machines vont bien

[⬅ Retour à l'AP1](../README.md)

> **En une phrase :** Zabbix **surveille en permanence toutes les machines** (est-ce qu'elle répond ? son disque est-il plein ? son processeur saturé ?) et **lève une alerte** dès que quelque chose ne va pas, avant que les utilisateurs ne s'en rendent compte.

| | |
|---|---|
| **Serveur** | **SRV-ZABBIX** – Debian 13 – `10.2.1.52` / `192.168.100.210` |
| **Logiciel** | Zabbix **7.0 LTS** (version longue durée), base PostgreSQL 17, interface web Apache en HTTPS |
| **Accès** | `https://192.168.100.210/zabbix` (le HTTP est redirigé vers le HTTPS) |
| **Surveille** | **12 équipements** : 5 Windows, 4 Linux, le pfSense, le TrueNAS et le routeur Cisco |

---

## 1. Comment ça marche

```mermaid
flowchart LR
    Z["📊 SRV-ZABBIX<br/>10.2.1.52"]
    Z -- "agent (10050)" --> WIN["5 Windows<br/>SRV-AD, SRV-AD2, SRV-VEEAM,<br/>POSTE-1, POSTE-2"]
    Z -- "agent (10050)" --> LIN["4 Linux<br/>GLPI, SUPERVISION,<br/>WAZUH, ZABBIX"]
    Z -- "ping" --> PING["pfSense · TrueNAS"]
    Z -- "SNMPv3 chiffré" --> R["Routeur R-REDONE"]
    VEEAM["Machines sauvegardées"] -- "trapper (10051)<br/>état des sauvegardes" --> Z
    Z -- "API en lecture seule" --> GR["Grafana<br/>(tableaux de bord)"]
```

## 2. Ce qui est surveillé

| Équipement | Méthode | Exemples de mesures |
|---|---|---|
| SRV-AD, SRV-AD2, SRV-VEEAM, POSTE-1, POSTE-2 | Agent Zabbix 2 (Windows) + ping | CPU, mémoire, disques, services Windows arrêtés, mémoire d'échange |
| SRV-GLPI, SRV-SUPERVISION, SRV-WAZUH, SRV-ZABBIX | Agent Zabbix 2 (Linux) + ping + **scénario web** | Ressources, et « la page d'accueil du site répond-elle bien en HTTP 200 ? » |
| pfSense, TrueNAS | Ping | La machine répond-elle ? |
| Routeur R-REDONE | SNMPv3 | 47 mesures : ports, trafic, CPU, mémoire (voir l'[AP2](../../AP2-Ouvrir-le-reseau/03-Supervision-du-routeur/README.md)) |
| Sauvegardes Veeam | Trapper | Résultat, âge de la dernière sauvegarde, nombre de points, espace du dépôt, copie TrueNAS |

**Sécurité de la supervision :**
- le port 10050 des agents n'accepte **que** SRV-ZABBIX (pare-feu de chaque machine) ;
- Grafana lit Zabbix avec un compte **en lecture seule**, par jeton : il ne peut rien modifier ;
- RGPD : historique gardé **90 jours**, tendances et journal d'audit **365 jours**, puis suppression automatique (`zabbix-rgpd.py`) ;
- compte invité désactivé, mots de passe de 12 caractères.

> 💡 **Ce que Zabbix a révélé le 03/12/2026 :** les agents Windows n'avaient en fait jamais été installés. Zabbix affichait « agent not available » depuis le 19/11, mais aucune notification n'était configurée, donc personne ne l'a vu. Les 5 agents ont été installés, et Zabbix a aussitôt remonté de vrais problèmes (disque de POSTE-1 plein à 80 %, mémoire saturée sur SRV-AD). **Leçon : une supervision ne sert que si quelqu'un regarde ses alertes.** Les alertes importantes sont maintenant affichées en haut de la page d'accueil de Grafana ([04](../04-Grafana-Prometheus-Loki/README.md)).

## 3. Mise en place, étape par étape

Zabbix a été installé sur un serveur Debian dédié, SRV-ZABBIX (`10.2.1.52`).

**Étape 1 – Installer le serveur.** `zabbix-setup.sh` installe Zabbix 7.0 LTS (version à support long) : le serveur qui collecte les mesures, sa base de données et l'interface web, servie en HTTPS.

**Étape 2 – Installer les agents.** Un agent est un petit programme qui répond aux questions de Zabbix. `zabbix-agent-linux.sh` l'installe sur les serveurs Linux. Sur Windows, `zabbix-agent-win.ps1` installe l'agent 2 après avoir vérifié la signature du paquet ; il est déposé dans le dossier partagé NETLOGON du domaine pour être lancé sur chaque machine. Chaque agent n'accepte les questions que du serveur Zabbix.

**Étape 3 – Déclarer les machines.** `zabbix-config.py` utilise l'API de Zabbix pour créer les groupes, les 12 hôtes et leur modèle (Windows, Linux, routeur Cisco). Un modèle apporte d'un coup les mesures et les seuils adaptés au type de machine. Le script crée aussi des scénarios web, qui vérifient régulièrement que les interfaces de GLPI, Grafana et Wazuh répondent.

**Étape 4 – Superviser les sauvegardes et le routeur.** Les éléments Veeam (créés par `zabbix-veeam.py`, voir [07](../07-Veeam-Sauvegarde/README.md)) reçoivent l'état des sauvegardes. Le routeur est interrogé en SNMPv3 chiffré (voir l'AP2).

**Étape 5 – Dessiner la carte.** `zabbix-carte.py` dessine la carte de l'infrastructure, avec chaque machine et son adresse, et en fait la page d'accueil : une machine en panne y apparaît en rouge.

**Étape 6 – Appliquer le RGPD.** `zabbix-rgpd.py` règle les durées de conservation de l'historique, désactive le compte invité et impose une politique de mots de passe.

**Comment vérifier :** dans *Surveillance → Hôtes*, l'icône de disponibilité de chaque hôte doit être verte ; arrêter un service surveillé fait apparaître un problème dans la minute.

---

## 📸 Preuves

> Toutes les captures sont aussi rassemblées sur une seule page : [captures/README.md](captures/README.md).

### La carte de l'infrastructure (page d'accueil de Zabbix)
![Carte Zabbix de l'infrastructure](captures/zabbix_carte_infrastructure.jpg)
*Chaque machine est colorée en direct selon son état (vert = OK). Les trois zones : réseau de la salle, VLAN 200, réseau Visiteurs. (Sur cette carte, SRV-AD est encore marqué « DHCP » : en réalité, le DHCP est assuré par le pfSense.)*

## 📂 Scripts

| Script | Rôle |
|---|---|
| [`zabbix-setup.sh`](scripts/zabbix-setup.sh) | Installe le serveur Zabbix 7.0 LTS |
| [`zabbix-config.py`](scripts/zabbix-config.py) | Crée par l'API les groupes, les hôtes, les modèles et les scénarios web |
| [`zabbix-carte.py`](scripts/zabbix-carte.py) | Dessine la carte de l'infrastructure et la page d'accueil |
| [`zabbix-agent-linux.sh`](scripts/zabbix-agent-linux.sh) | Installe l'agent sur un serveur Linux |
| [`zabbix-agent-win.ps1`](scripts/zabbix-agent-win.ps1) | Installe l'agent sur une machine Windows (déposé dans NETLOGON), après vérification de la signature de l'installateur |
| [`zabbix-rgpd.py`](scripts/zabbix-rgpd.py) | Durées de conservation, compte invité, politique de mots de passe |
