# AP1 – Superviser, contrôler et sécuriser le système d'information

[⬅ Accueil](../README.md) · [➡ AP2](../AP2-Ouvrir-le-reseau/README.md)

> **Problématique :** *L'infrastructure de RedOne fonctionne : un annuaire, des postes, des partages. Mais fonctionner ne suffit plus. Comment la rendre **maîtrisée**, c'est-à-dire surveillée, protégée, sauvegardée et conforme au RGPD, alors qu'elle héberge des données de santé ?*

**Contexte :** laboratoire pharmaceutique RedOne, site pilote de Paris ([contexte complet](../annexes/Contexte_RedOne.md)). Maquette sur l'hyperviseur Proxmox de la section.

---

## 1. Pourquoi c'est devenu indispensable

- **Les attaques sont industrielles.** Les rançongiciels chiffrent les serveurs et les sauvegardes, puis exigent une rançon. Hôpitaux et laboratoires sont des cibles privilégiées : leurs données valent cher et leur activité ne peut pas s'arrêter.
- **La loi l'impose.** Le **RGPD** exige de protéger les données personnelles (art. 32) et de signaler une fuite à la CNIL **sous 72 h**. Les données de santé sont des **données sensibles** (art. 9). La directive **NIS 2** étend en plus les obligations de cybersécurité au secteur pharmaceutique.
- **Il faut pouvoir le prouver.** Les référentiels reconnus (**ANSSI**, **CIS Benchmarks**, **ISO 27001**) permettent de montrer, chiffres à l'appui, que le SI est maîtrisé.

**Le fil conducteur de l'AP1 :** *on ne protège bien que ce que l'on voit.*

```mermaid
flowchart LR
    A["1️⃣ Contrôler<br/>qui a accès<br/><i>AD · GLPI</i>"] --> B["2️⃣ Superviser<br/>voir l'état du SI<br/><i>Zabbix · Grafana</i>"]
    B --> C["3️⃣ Détecter<br/>repérer les attaques<br/><i>Wazuh · ClamAV</i>"]
    C --> D["4️⃣ Protéger<br/>fermer les portes<br/><i>pare-feux · HTTPS · chiffrement</i>"]
    D --> E["5️⃣ Réparer<br/>sauvegarder, restaurer<br/><i>Veeam · TrueNAS · PRA</i>"]
    E --> F["6️⃣ Prouver<br/>la conformité<br/><i>RGPD</i>"]
```

## 2. Le point de départ

| Au départ | Ce qui manquait |
|---|---|
| 1 contrôleur de domaine (`RedOne.local`), 2 postes, le pfSense commun de la salle | aucune vision de l'état des machines |
| des comptes et des partages | aucune détection d'attaque, pas d'antivirus centralisé |
| des données de santé sur le serveur | aucune règle de pare-feu sur les machines, mots de passe faibles |
| une sauvegarde **répliquée aux États-Unis** | aucune sauvegarde locale testée, et un transfert de données de santé hors de l'UE |

## 3. L'infrastructure construite

```mermaid
flowchart TB
    subgraph ID["Identités et parc"]
        AD["SRV-AD · SRV-AD2<br/>Active Directory"]
        GLPI["SRV-GLPI<br/>parc et tickets"]
    end
    subgraph SUP["Supervision"]
        ZBX["SRV-ZABBIX<br/>mesures et alertes"]
        GRA["SRV-SUPERVISION<br/>Grafana · Prometheus · Loki"]
    end
    subgraph SEC["Sécurité"]
        WZ["SRV-WAZUH<br/>SIEM"]
        AV["ClamAV · Defender"]
    end
    subgraph SAV["Sauvegarde"]
        VE["SRV-VEEAM"]
        NAS["TrueNAS"]
    end
    AD -- "comptes (LDAP)" --> GLPI
    AD -- "sauvegarde 0 h 30" --> VE --> |"copie 4 h"| NAS
    ZBX -- "agents sur toutes les machines" --> AD
    WZ -- "agents sur toutes les machines" --> AD
    ZBX --> GRA
    WZ --> GRA
    AV --> WZ
    VE -- "état des sauvegardes" --> ZBX
```

| # | Service | À quoi il sert (en une phrase) | Machine | Fiche |
|---|---|---|---|---|
| 01 | **Active Directory** | Dit **qui est qui** et **qui a droit à quoi** ; impose les règles de sécurité à tous les postes (GPO) | SRV-AD `10.2.1.10`, SRV-AD2 `10.2.1.9` | [📂 ouvrir](01-Active-Directory/README.md) |
| 02 | **GLPI** | Inventaire du matériel et guichet des tickets, attribués automatiquement au bon service | SRV-GLPI `10.2.1.50` | [📂 ouvrir](02-GLPI/README.md) |
| 03 | **Zabbix** | Prend le pouls de **chaque machine** et lève une alerte si quelque chose ne va pas | SRV-ZABBIX `10.2.1.52` | [📂 ouvrir](03-Zabbix/README.md) |
| 04 | **Grafana, Prometheus, Loki** | Rassemble **toutes les informations sur un seul écran** | SRV-SUPERVISION `10.2.1.3` | [📂 ouvrir](04-Grafana-Prometheus-Loki/README.md) |
| 05 | **Wazuh** | Lit les journaux de sécurité, **détecte les attaques** et bloque la force brute | SRV-WAZUH `10.2.1.51` | [📂 ouvrir](05-Wazuh/README.md) |
| 06 | **ClamAV / Defender** | Antivirus sur **toutes** les machines | toutes | [📂 ouvrir](06-ClamAV/README.md) |
| 07 | **Veeam** | Sauvegarde chaque nuit et permet de **restaurer** | SRV-VEEAM `10.2.1.53` | [📂 ouvrir](07-Veeam-Sauvegarde/README.md) |
| 08 | **TrueNAS** | 2ᵉ copie **chiffrée** des sauvegardes, protégée par des snapshots | TrueNAS `10.2.1.7` | [📂 ouvrir](08-TrueNAS/README.md) |
| 09 | **Pare-feux et certificats** | Ferme tout ce qui n'est pas nécessaire ; HTTPS avec l'autorité interne | toutes | [📂 ouvrir](09-Pare-feux-et-certificats/README.md) |

Les adresses complètes sont dans le [plan d'adressage](../README.md#plan-dadressage-relevé-sur-les-machines-le-03122026), relevé sur les machines elles-mêmes.

### Qui surveille quoi (au 03/12/2026)

| Machine | Agent Zabbix | Agent Wazuh | Antivirus | Sauvegarde |
|---|---|---|---|---|
| SRV-AD | ✅ | ✅ | Defender | ✅ Veeam, chaque nuit |
| SRV-AD2 | ✅ | ✅ | Defender | ✅ Veeam, chaque nuit |
| SRV-VEEAM | ✅ | ✅ | Defender | c'est le dépôt (+ copie TrueNAS) |
| POSTE-1, POSTE-2 | ✅ | ✅ | Defender | Veeam installé, job à créer |
| SRV-GLPI | ✅ | ✅ | ClamAV | export nocturne de la base (sur la VM) |
| SRV-SUPERVISION | ✅ | ✅ | ClamAV + temps réel + ClamUI | reconstruction depuis Git |
| SRV-ZABBIX | ✅ | ✅ | ClamAV | reconstruction depuis Git |
| SRV-WAZUH | ✅ | *(c'est le serveur)* | ClamAV | reconstruction depuis Git |
| TrueNAS, pfSense | ping | – | – | snapshots (TrueNAS) |

## 4. Être conforme au RGPD

| Principe | Mesure appliquée |
|---|---|
| Registre des traitements (art. 30) | 8 traitements recensés : finalité, base légale, durée, accès ([registre](../annexes/Conformite_RGPD.md#31-registre-des-traitements-art-30)) |
| Limitation de la conservation | suppression automatique : Wazuh 180 j, Zabbix 90 / 365 j, Loki et Prometheus 30 j, Veeam 14 j |
| Minimisation | le SIEM ne copie pas le contenu des fichiers de santé ; Grafana n'envoie rien à des tiers |
| Sécurité (art. 32) | HTTPS signé par l'AC interne, sauvegardes chiffrées, pare-feux, mots de passe de 12 caractères |
| Information des personnes | message légal avant chaque connexion Windows, bannière SSH |
| Localisation | données et sauvegardes **en France** |

Détail, preuves et commandes de vérification : [Conformité RGPD](../annexes/Conformite_RGPD.md).

## 5. Pouvoir réparer : le PRA

Le [plan de reprise d'activité](../annexes/Procedure_PRA.md) dit **qui fait quoi, dans quel ordre**, pour 6 scénarios : fichier supprimé, perte d'un contrôleur, perte du serveur de sauvegarde, perte d'un serveur Linux, rançongiciel, perte de la salle.

**Un incident réel a servi de test le 03/12/2026 :** SRV-VEEAM ne redémarrait plus. La clé BitLocker, enregistrée dans l'AD par GPO, a permis de le réparer, et les sauvegardes ont été relancées avec succès ([détail](07-Veeam-Sauvegarde/README.md#4-incident-réel-du-03122026--panne-de-srv-veeam)).

## 6. Bilan

| Avant | Après |
|---|---|
| on découvre une panne quand un utilisateur appelle | Zabbix et Grafana affichent l'état de chaque machine, avec un bandeau d'alertes |
| une attaque passe inaperçue | Wazuh la détecte, et bloque la force brute SSH |
| pas d'antivirus centralisé | ClamAV ou Defender sur chaque machine, détections dans Wazuh |
| sauvegarde aux États-Unis, jamais testée | sauvegarde 3-2-1 en France, chiffrée, supervisée, restauration testée |
| aucune règle | pare-feux, certificats, chiffrement, mots de passe, RGPD appliqué |

**Limites et suites :**
- envoyer les alertes par mail ou Telegram (aujourd'hui elles s'affichent dans Zabbix et Grafana) ;
- sauvegarder aussi les serveurs Linux de supervision et créer le job Veeam des postes ;
- ajouter une 3ᵉ copie hors site, dans l'UE ;
- remonter le score CIS (53 %) ;
- tester la restauration complète d'un serveur.

Et une question reste ouverte : le SI est maîtrisé **à l'intérieur**… mais il n'est pas seul au monde. C'est l'objet de l'**[AP2](../AP2-Ouvrir-le-reseau/README.md)**.
