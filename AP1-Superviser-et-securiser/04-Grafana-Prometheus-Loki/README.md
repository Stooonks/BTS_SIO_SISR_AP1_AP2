# 04 – Grafana, Prometheus et Loki : tout voir sur un seul écran

[⬅ Retour à l'AP1](../README.md)

> **En une phrase :** SRV-SUPERVISION rassemble **toutes les informations de l'infrastructure** (santé des serveurs, alertes de sécurité, antivirus, sauvegardes, routeur) et les affiche dans des **tableaux de bord Grafana** lisibles d'un coup d'œil.

| | |
|---|---|
| **Serveur** | **SRV-SUPERVISION** (VM 204, nommée « Debian » dans Proxmox) – Debian 13 – `10.2.1.3` / `192.168.100.204` |
| **Logiciels** | Grafana 13.3, Prometheus 2.53, Loki 3.7, Grafana Alloy 1.22, node_exporter, ClamAV et ClamUI ([06](../06-ClamAV/README.md)) |
| **Accès** | `https://192.168.100.204:3000` |

---

## 1. Qui fait quoi : les quatre outils

| Outil | Son rôle, en une phrase | Image |
|---|---|---|
| **Prometheus** | **Mesure des chiffres** à intervalles réguliers (CPU, RAM, disque…) et les garde 30 jours. | le thermomètre |
| **node_exporter** | Petit programme sur chaque serveur Linux qui **donne ses chiffres** à Prometheus (port 9100). | le capteur |
| **Loki** | **Range les journaux** (les lignes de texte des événements) pour pouvoir les chercher. | les archives |
| **Grafana Alloy** | **Ramasse les journaux** (alertes Wazuh, état des sauvegardes, journaux du routeur, ClamAV) et les envoie à Loki. | le facteur |
| **Grafana** | **Affiche tout** : chiffres de Prometheus, journaux de Loki, mesures de Zabbix. Et lève des alertes. | l'écran de contrôle |

> **Métrique ou journal ?** Une **métrique** est un nombre qui évolue (« CPU = 23 % »). Un **journal** (log) est une phrase qui raconte un événement (« échec de connexion de l'IP 10.2.1.52 »). Prometheus s'occupe des métriques, Loki des journaux.

## 2. Comment les données arrivent

```mermaid
flowchart LR
    subgraph SOURCES["Sources"]
        NE["node_exporter<br/>GLPI · WAZUH · ZABBIX · SUPERVISION"]
        WZ["SRV-WAZUH<br/>alertes de sécurité"]
        VE["SRV-AD, SRV-AD2, postes<br/>état des sauvegardes Veeam"]
        RT["Routeur R-REDONE<br/>journaux (dont visiteurs)"]
        CL["ClamAV<br/>journaux antivirus"]
        ZB["SRV-ZABBIX"]
    end
    subgraph SUP["SRV-SUPERVISION 10.2.1.3"]
        P["Prometheus<br/>:9090 – 30 jours"]
        A["Grafana Alloy"]
        L["Loki<br/>:3100 – 30 jours<br/>(routeur : 1 an)"]
        G["Grafana<br/>:3000 HTTPS"]
    end
    NE -- "métriques :9100" --> P
    WZ -- "syslog :5514" --> A
    VE -- "syslog :5515" --> A
    RT -- "syslog :5516<br/>(via rsyslog)" --> A
    CL -- "fichiers locaux" --> A
    A --> L
    P --> G
    L --> G
    ZB -- "API (lecture seule)" --> G
```

## 3. Les tableaux de bord

| Tableau de bord | Ce qu'on y voit |
|---|---|
| **RedOne – Centre de supervision sécurité** *(page d'accueil)* | En haut, le bandeau **🚨 Alertes en cours**. Puis l'essentiel en 10 secondes : serveurs en ligne, alertes Prometheus, état de l'antivirus, alertes Wazuh, échecs d'authentification. Ensuite le détail serveurs, sécurité Wazuh et ClamAV. |
| **RedOne – Zabbix** | Disponibilité de chaque machine (ping, agent), sauvegardes Veeam, ressources CPU, mémoire et disque |
| **RedOne – Vue d'ensemble supervision** | Les métriques Prometheus des serveurs Linux |
| **ClamAV** | État de l'antivirus, signatures, analyses, détections ([06](../06-ClamAV/README.md)) |
| **RedOne – Routeur R-REDONE** | État, trafic, sécurité et réseau Visiteurs du routeur ([AP2](../../AP2-Ouvrir-le-reseau/03-Supervision-du-routeur/README.md)) |

## 4. Les alertes de Grafana

4 règles, dans le dossier *RedOne – Alertes*, affichées dans le bandeau de la page d'accueil :

| Règle | Se déclenche quand… |
|---|---|
| Serveur RedOne injoignable | une machine ne répond plus au ping depuis 5 min (9 équipements surveillés) |
| Sauvegarde Veeam en retard | la dernière sauvegarde a plus de 26 h, **ou si SRV-VEEAM n'envoie plus rien** (serveur arrêté) |
| Sauvegarde Veeam en échec | le résultat de la dernière sauvegarde n'est pas « succès » |
| Disque Linux presque plein | un disque dépasse 90 % pendant 15 min |

## 5. Sécurité et RGPD

- **HTTPS** avec un certificat signé par l'autorité interne `RedOne-AC-Racine`, TLS 1.2 minimum, en-tête HSTS ;
- pas d'inscription libre, pas d'accès anonyme ;
- **aucune donnée ne sort** vers Internet : statistiques d'usage, vérification des mises à jour et avatars Gravatar sont désactivés ;
- Prometheus et Loki **ne sont pas joignables** depuis le réseau, seul Grafana l'est (pare-feu nftables) ;
- conservation limitée : métriques 30 jours, journaux 30 jours, sauf le journal des connexions des visiteurs (1 an, obligation légale de l'AP2).

---

## 📸 Preuves

### Le centre de supervision sécurité (page d'accueil)
![Centre de supervision sécurité](captures/grafana_soc_01_vue_ensemble.jpg)
*La première ligne répond à « est-ce que tout va bien ? » en 10 secondes : vert = rien à faire, orange = à surveiller, rouge = intervenir.*

### La santé des serveurs
![Santé des serveurs](captures/grafana_soc_02_serveurs.jpg)
*CPU, mémoire et disque de chaque serveur Linux (Prometheus). Les lignes pointillées sont les seuils d'alerte.*

### Le tableau de bord Zabbix dans Grafana
![Zabbix dans Grafana](captures/grafana_zabbix_01.jpg)
*Grafana affiche les données de Zabbix : disponibilité des machines, ping, sauvegardes.*

## 📂 Scripts

| Script | Rôle |
|---|---|
| [`prometheus.yml`](scripts/prometheus.yml) · [`redone-alerts.yml`](scripts/redone-alerts.yml) | Cibles surveillées par Prometheus et règles d'alerte |
| [`loki-config.yml`](scripts/loki-config.yml) | Stockage des journaux et durées de conservation |
| [`config.alloy`](scripts/config.alloy) | Collecte des journaux : Wazuh, Veeam, routeur, ClamAV |
| [`gen_dashboard.py`](scripts/gen_dashboard.py) → [`redone-soc.json`](scripts/redone-soc.json) | Génère le centre de supervision sécurité |
| [`gen_zabbix_dashboard.py`](scripts/gen_zabbix_dashboard.py) → [`redone-zabbix.json`](scripts/redone-zabbix.json) | Génère le tableau de bord Zabbix |
| [`redone-overview.json`](scripts/redone-overview.json) | Vue d'ensemble Prometheus |
| [`https-rgpd.sh`](scripts/https-rgpd.sh) | HTTPS et durcissement de Grafana (et de Zabbix) |
