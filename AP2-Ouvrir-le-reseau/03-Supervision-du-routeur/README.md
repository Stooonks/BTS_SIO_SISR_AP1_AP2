# 03 – Superviser le routeur : le raccorder aux outils de l'AP1

[⬅ Retour à l'AP2](../README.md)

> **En une phrase :** le routeur envoie ses **journaux** à Wazuh et à Loki, répond aux questions de **Zabbix** en SNMPv3 chiffré, et se met à **l'heure** de l'Active Directory. Tout s'affiche dans un tableau de bord Grafana dédié.

| Lien | Configuration | Effet |
|---|---|---|
| **Wazuh** (journaux de sécurité) | `logging host 192.168.100.209` (syslog UDP 514) | Connexions, échecs, modifications de configuration avec leur auteur → alertes 4722, 4724, 100120 à 100125 |
| **Loki** (archives des journaux) | `logging host 192.168.100.204 transport udp port 5516` | Journaux conservés, dont le journal légal des visiteurs (1 an) |
| **Zabbix** (mesures) | SNMPv3 *authPriv* (SHA + AES-128), lecture seule, ACL `SNMP-ZABBIX` : seul `192.168.100.210` | 47 mesures (ports, trafic, CPU, mémoire) et 20 alertes automatiques |
| **NTP** (heure) | `ntp server 10.2.1.10 prefer` (SRV-AD), `ntp server 192.168.100.1` (pfSense) | Horloge juste : elle avançait de 18 min |

---

## 1. Comment ça marche

```mermaid
flowchart LR
    R["📡 R-REDONE<br/>192.168.100.212"]
    R -- "syslog UDP 514" --> W["🛡️ SRV-WAZUH<br/>192.168.100.209<br/>règles 100120-100125"]
    R -- "syslog UDP 5516" --> S["SRV-SUPERVISION<br/>192.168.100.204<br/>rsyslog → Alloy → Loki"]
    Z["📊 SRV-ZABBIX<br/>192.168.100.210"] -- "SNMPv3 chiffré<br/>(seul autorisé)" --> R
    AD["SRV-AD<br/>10.2.1.10"] -- "NTP (heure)" --> R
    W --> G["Grafana<br/>RedOne – Routeur R-REDONE"]
    S --> G
    Z --> G
```

## 2. Ce que Wazuh détecte sur le routeur

| Règle | Niveau | Événement |
|---|---|---|
| 4722 / 4724 | – / 9 | Connexion réussie / échec de connexion au routeur (règles Cisco fournies par Wazuh) |
| **100120** | 12 | **Attaque par force brute**, le routeur bloque les connexions |
| 100121 | 3 | Fin du blocage |
| **100122** | 8 | **Configuration modifiée** (avec l'auteur) |
| 100123 | 7 | Un visiteur a tenté d'accéder au réseau interne |
| **100124** | 10 | 10 tentatives d'un visiteur en 1 min : **balayage probable** |
| 100125 | 10 | Appareil non autorisé branché sur une prise |

## 3. Le tableau de bord Grafana « RedOne – Routeur R-REDONE »

Il rassemble l'état, les performances, le trafic, la sécurité (connexions, échecs, attaques bloquées, modifications), le réseau Visiteurs et la sauvegarde de la configuration.

---

## 📸 Preuves

### État et performances du routeur
![Routeur R-REDONE : état](captures/01_routeur_etat.jpg)
*Disponibilité, CPU, mémoire, état et trafic de chaque port (Zabbix en SNMPv3).*

### Sécurité du routeur
![Routeur R-REDONE : sécurité](captures/02_routeur_securite.jpg)
*Connexions réussies, échecs, attaques bloquées et modifications de configuration, à partir des alertes Wazuh.*

## 📂 Fichiers

| Fichier | Rôle |
|---|---|
| [`03-snmpv3-zabbix.txt`](03-snmpv3-zabbix.txt) | SNMPv3 *authPriv*, lecture seule, ACL : seul SRV-ZABBIX (clés insérées à l'envoi, jamais dans le dépôt) |
| [`04-ntp.txt`](04-ntp.txt) | Heure synchronisée sur l'AD et le pfSense |
| [`09-journaux-loki.txt`](09-journaux-loki.txt) | Journaux envoyés aussi à SRV-SUPERVISION (Loki) |
| [`scripts/zabbix-routeur.py`](scripts/zabbix-routeur.py) | Crée l'hôte R-REDONE dans Zabbix (modèle Cisco IOS by SNMP) |
| [`scripts/zabbix-vues.py`](scripts/zabbix-vues.py) | Tableau de bord du routeur dans Zabbix |
| [`scripts/gen_routeur_dashboard.py`](scripts/gen_routeur_dashboard.py) → [`redone-routeur.json`](scripts/redone-routeur.json) | Génère le tableau de bord Grafana du routeur |
