# BTS SIO SISR – Ateliers de professionnalisation RedOne

Infrastructure du **laboratoire pharmaceutique RedOne** (site pilote de Paris), montée sur l'hyperviseur **Proxmox** de la section et sur un **routeur Cisco physique**.

| Atelier | La question posée | Ce qui a été construit |
|---|---|---|
| **[AP1 – Superviser et sécuriser](AP1-Superviser-et-securiser/README.md)** | L'infrastructure fonctionne… mais comment la rendre **maîtrisée** : surveillée, protégée, sauvegardée et conforme au RGPD ? | Active Directory, GLPI, Zabbix, Grafana, Wazuh, ClamAV, Veeam, TrueNAS, pare-feux et certificats |
| **[AP2 – Ouvrir le réseau](AP2-Ouvrir-le-reseau/README.md)** | Le réseau interne est sécurisé… mais comment **s'ouvrir vers l'extérieur sans s'exposer** ? | Routeur Cisco durci et supervisé, réseau Visiteurs isolé, traçabilité légale, sauvegarde de la configuration |

---

## Schéma général

```mermaid
flowchart TB
    INTERNET(("🌐 Internet"))

    subgraph SALLE["Réseau de la salle – 192.168.100.0/24 (administration)"]
        ADMIN["💻 Poste d'administration<br/>192.168.100.141"]
        PVE["🖥️ Proxmox VE (hyperviseur)<br/>192.168.100.2"]
    end

    PF["🧱 pfSense de l'école<br/>salle : 192.168.100.1<br/>VLAN 200 : 10.2.1.1"]

    subgraph V200["VLAN 200 – serveurs et postes RedOne – 10.2.1.0/24"]
        direction LR
        subgraph WIN["Windows"]
            AD["SRV-AD<br/>AD · DNS · AC<br/>10.2.1.10"]
            AD2["SRV-AD2<br/>AD · DNS<br/>10.2.1.9"]
            VEEAM["SRV-VEEAM<br/>sauvegarde<br/>10.2.1.53"]
            P1["POSTE-1<br/>10.2.1.11"]
            P2["POSTE-2<br/>10.2.1.15"]
        end
        subgraph LIN["Linux (Debian 13)"]
            GLPI["SRV-GLPI<br/>parc et support<br/>10.2.1.50"]
            ZBX["SRV-ZABBIX<br/>supervision<br/>10.2.1.52"]
            SUP["SRV-SUPERVISION<br/>Grafana · Prometheus · Loki · ClamAV<br/>10.2.1.3"]
            WZ["SRV-WAZUH<br/>SIEM<br/>10.2.1.51"]
        end
        NAS["TrueNAS<br/>2ᵉ copie chiffrée<br/>10.2.1.7"]
    end

    subgraph AP2["AP2 – frontière et visiteurs"]
        R["📡 R-REDONE<br/>Cisco C1111-4P<br/>192.168.100.212"]
        VIS1["Visiteurs G0/0/1<br/>10.2.3.0/24"]
        VIS2["Visiteurs VLAN 150<br/>10.2.4.0/24"]
    end

    INTERNET --- PF
    PF --- SALLE
    PF --- V200
    SALLE --- R
    R --- VIS1
    R --- VIS2
```

> **Comment lire ce schéma :** le **pfSense** est le carrefour. Il relie Internet, le réseau de la salle (d'où l'on administre) et le **VLAN 200**, où vivent toutes les machines RedOne. Le **routeur Cisco** (AP2) est branché sur le réseau de la salle et crée à côté un **réseau Visiteurs** qui n'a accès qu'à Internet.

## Plan d'adressage (relevé sur les machines le 03/12/2026)

| Machine | VM Proxmox | Système | VLAN 200 `10.2.1.0/24` | Salle `192.168.100.0/24` | Rôle en une phrase |
|---|---|---|---|---|---|
| pfSense *(fourni par l'école, non administré par moi)* | *école* | pfSense | `.1` | `.1` | Pare-feu et passerelle : relie Internet, la salle et le VLAN 200 ; **distribue les adresses (DHCP)** du VLAN 200 |
| SRV-AD *(nom Windows : `REDONE`)* | *fournie* | Windows Server 2022 | `.10` | – | Annuaire (comptes, groupes, GPO), DNS, autorité de certification |
| SRV-AD2 | 206 | Windows Server 2022 | `.9` | – | 2ᵉ contrôleur de domaine : prend le relais si SRV-AD tombe |
| SRV-VEEAM | 211 | Windows Server 2025 | `.53` | `.211` | Reçoit les sauvegardes Veeam et les recopie sur le TrueNAS |
| POSTE-1 | *fournie* | Windows 10 Pro | `.11` (fixe) | – | Poste utilisateur du domaine |
| POSTE-2 | 203 | Windows 10 Pro | `.15` (DHCP) | – | Poste utilisateur du domaine |
| SRV-GLPI | 208 | Debian 13 | `.50` | `.208` | Inventaire du parc et tickets de support |
| SRV-SUPERVISION *(nom dans Proxmox : `Debian`)* | 204 | Debian 13 | `.3` | `.204` | Tableaux de bord Grafana, métriques Prometheus, journaux Loki, antivirus ClamAV |
| SRV-ZABBIX | 210 | Debian 13 | `.52` | `.210` | Surveille toutes les machines et déclenche les alertes |
| SRV-WAZUH | 209 | Debian 13 | `.51` | `.209` | SIEM : analyse les journaux de sécurité et détecte les attaques |
| TrueNAS | 205 | TrueNAS 25.10.1 | `.7` | – | Stockage : 2ᵉ copie chiffrée des sauvegardes |
| Proxmox VE | – | Proxmox | – | `.2` | Hyperviseur qui fait tourner toutes les VM |
| R-REDONE | *(physique)* | Cisco IOS-XE 16.8 | – | `.212` | Routeur de bordure et réseau Visiteurs (AP2) |
| Poste d'administration | *(physique)* | Windows 11 | – | `.141` | Seul poste autorisé à administrer le routeur et les serveurs en SSH |

Domaine Active Directory : **`RedOne.local`** (nom NetBIOS `REDONE0`).

---

## Organisation du dépôt

```
AP1-Superviser-et-securiser/
├── README.md                    ← l'AP1 en entier : problème, démarche, résultat
├── 01-Active-Directory/         ← un dossier par service :
├── 02-GLPI/                        README.md  = à quoi il sert, comment il marche, preuves
├── 03-Zabbix/                      captures/  = les copies d'écran
├── 04-Grafana-Prometheus-Loki/     scripts/   = les scripts qui l'ont configuré
├── 05-Wazuh/
├── 06-ClamAV/
├── 07-Veeam-Sauvegarde/
├── 08-TrueNAS/
└── 09-Pare-feux-et-certificats/

AP2-Ouvrir-le-reseau/
├── README.md
├── 01-Etat-des-lieux/           ← le routeur tel qu'il était au départ
├── 02-Securisation-du-routeur/  ← comptes, SSH, ACL, anti-force brute
├── 03-Supervision-du-routeur/   ← Wazuh, Zabbix (SNMPv3), NTP, Grafana
├── 04-Reseau-Visiteurs/         ← DHCP, NAT, ACL, journal légal des connexions
├── 05-Sauvegarde-de-la-configuration/
├── outils-console/              ← scripts pour piloter le routeur par câble console
└── running-config-final.txt     ← configuration finale du routeur

annexes/
├── Contexte_RedOne.md           ← l'entreprise et son cahier des charges
├── Procedure_PRA.md             ← que faire, dans quel ordre, quand tout tombe
├── Conformite_RGPD.md           ← chaque exigence du RGPD et sa preuve
└── Veille_Portfolio.md
```

## Règles du dépôt

- **Aucun mot de passe, clé ou jeton** n'est versionné : les scripts lisent les secrets sur les serveurs, et les identifiants sont conservés hors dépôt.
- Les comptes et les données de la maquette (dont les données de santé) sont **fictifs**.
