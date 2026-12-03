# AP2 – Le réseau est sécurisé… mais n'existe-t-il que le réseau interne ?

[⬅ Accueil](../README.md) · [⬅ AP1](../AP1-Superviser-et-securiser/README.md)

> **Problématique :** *L'AP1 a rendu le SI de RedOne maîtrisé **à l'intérieur**. Mais une entreprise ne vit pas en vase clos : elle sort sur Internet, elle reçoit des visiteurs qui veulent du réseau, et tout passe par un équipement de bordure, le routeur. Comment **ouvrir le réseau vers l'extérieur sans s'exposer**, et garder la trace de ce qui le traverse ?*

---

## 1. Le constat : la frontière était le point faible

Dans l'AP1, chaque serveur a été protégé. Mais le **routeur**, qui relie le réseau à l'extérieur, n'avait jamais été configuré. Or s'il est compromis, tout le reste l'est : un attaquant peut détourner le trafic, ouvrir l'accès aux serveurs ou couper le site.

Deux exigences s'ajoutent :
- le **cahier des charges** RedOne : *« le VLAN Visiteurs accède **uniquement** aux serveurs DNS et DHCP et à Internet »* ;
- la **loi** : quiconque offre un accès Internet au public doit **conserver les données de connexion pendant un an** (Code des postes et communications électroniques, art. L34-1).

L'AP2 répond donc à trois questions, sur un **routeur physique Cisco C1111-4P** (IOS-XE 16.8) :

```mermaid
flowchart LR
    A["🔒 BLOQUER<br/>empêcher qu'on prenne<br/>le contrôle du routeur"] --> B["🚪 OUVRIR SANS EXPOSER<br/>Internet pour les visiteurs,<br/>sans le réseau RedOne"]
    B --> C["📜 TRACER ET RÉPARER<br/>savoir qui est passé,<br/>pouvoir reconstruire le routeur"]
```

## 2. Le schéma

```mermaid
flowchart TB
    INTERNET(("🌐 Internet"))
    PF["🧱 pfSense<br/>192.168.100.1 · 10.2.1.1"]
    subgraph SALLE["Réseau de la salle 192.168.100.0/24"]
        ADM["💻 Poste d'admin<br/>.141"]
        SUP["Serveurs de l'AP1<br/>Wazuh .209 · Zabbix .210<br/>Supervision .204 · Veeam .211"]
    end
    subgraph RT["📡 R-REDONE – Cisco C1111-4P"]
        G000["G0/0/0 – administration<br/>192.168.100.212<br/>NAT outside"]
        G001["G0/0/1 – Visiteurs<br/>10.2.3.1/24"]
        V150["VLAN 150 – 4 prises Visiteurs<br/>G0/1/0 à G0/1/3<br/>10.2.4.1/24"]
    end
    V200["VLAN 200 RedOne<br/>10.2.1.0/24"]
    VIS1["💻 Visiteur<br/>10.2.3.x"]
    VIS2["💻 Visiteur<br/>10.2.4.x"]

    INTERNET --- PF
    PF --- SALLE
    PF --- V200
    SALLE --- G000
    G001 --- VIS1
    V150 --- VIS2
    VIS1 -. "❌ ACL : réseaux internes interdits" .-> V200
    VIS2 -. "✅ NAT → Internet" .-> INTERNET
```

| Interface | Adresse | Rôle |
|---|---|---|
| G0/0/0 | `192.168.100.212/24` | Administration (SSH), envoi des journaux, sortie Internet des visiteurs (NAT) ; route par défaut vers `192.168.100.1` |
| G0/0/1 | `10.2.3.1/24` | Prise Visiteurs routée |
| VLAN 150 (G0/1/0 à G0/1/3) | `10.2.4.1/24` | 4 prises Visiteurs du switch intégré |

## 3. Les étapes

| # | Étape | En une phrase | Fiche |
|---|---|---|---|
| 01 | **État des lieux** | Le routeur n'avait aucun mot de passe, aucun journal, et l'heure fausse de 18 min | [📂 ouvrir](01-Etat-des-lieux/README.md) |
| 02 | **Sécuriser le routeur** | Compte nominatif, SSH v2 seul, ACL d'administration, blocage après 3 échecs, services inutiles coupés | [📂 ouvrir](02-Securisation-du-routeur/README.md) |
| 03 | **Superviser le routeur** | Journaux vers Wazuh et Loki, Zabbix en SNMPv3 chiffré, heure de l'AD, tableau de bord Grafana | [📂 ouvrir](03-Supervision-du-routeur/README.md) |
| 04 | **Le réseau Visiteurs** | DHCP, NAT vers Internet, ACL qui interdit tout le réseau interne, journal des connexions gardé 1 an | [📂 ouvrir](04-Reseau-Visiteurs/README.md) |
| 05 | **Sauvegarder la configuration** | SRV-VEEAM la récupère par clé SSH, garde chaque version modifiée, la copie sur le TrueNAS | [📂 ouvrir](05-Sauvegarde-de-la-configuration/README.md) |

La configuration finale complète du routeur (mots de passe masqués) : [`running-config-final.txt`](running-config-final.txt). Les outils pour piloter le routeur par câble console : [`outils-console/`](outils-console/README.md).

## 4. Bilan

| Question de départ | Réponse apportée |
|---|---|
| Le routeur était-il protégé ? | Non → compte nominatif, SSH v2 seul, ACL, blocage après 3 échecs, services inutiles coupés |
| Voit-on ce qui se passe à la frontière ? | Oui → Wazuh (alertes), Zabbix (SNMPv3), Grafana (tableau de bord dédié), heure synchronisée |
| Peut-on accueillir des visiteurs sans risque ? | Oui → réseau Visiteurs isolé : DNS et Internet seulement, tout le reste bloqué et journalisé |
| Respecte-t-on la loi ? | Oui → journal des connexions conservé 1 an (L34-1), bannière légale, durées limitées ailleurs (RGPD) |
| Peut-on reconstruire le routeur ? | Oui → configuration sauvegardée automatiquement, versionnée, copiée hors du serveur |

**Limites et suites :**
- **VPN pour les 540 visiteurs médicaux nomades**, pour qu'ils accèdent au siège de façon chiffrée ;
- **portail captif** d'acceptation de charte pour le Wi-Fi Visiteurs, et **802.1X** sur un vrai switch d'accès ;
- **mise à jour d'IOS-XE** : la 16.8 n'accepte que des algorithmes SSH anciens (SHA-1) ;
- authentification des administrateurs sur l'AD (**RADIUS**, avec `aaa new-model`) ;
- **réduire le niveau de privilège** du compte `svc-sauvegarde` (aujourd'hui 15) à la seule lecture de la configuration ;
- restauration de la configuration chronométrée dans le PRA.
