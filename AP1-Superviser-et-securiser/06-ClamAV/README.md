# 06 – ClamAV (et Defender) : l'antivirus sur toutes les machines

[⬅ Retour à l'AP1](../README.md)

> **En une phrase :** chaque machine a un antivirus. **ClamAV** sur les serveurs Linux, **Microsoft Defender** sur les machines Windows. Leurs détections remontent dans Wazuh et Grafana.

| Machines | Antivirus | Protection en temps réel | Remontée |
|---|---|---|---|
| **SRV-SUPERVISION** | ClamAV 1.4 + interface graphique **ClamUI** | ✅ `clamonacc` : chaque fichier ouvert est analysé | Grafana (tableau de bord ClamAV), Loki, Wazuh |
| SRV-GLPI, SRV-WAZUH, SRV-ZABBIX | ClamAV 1.4 *(depuis le 03/12/2026)* | démon `clamd` actif + analyse hebdomadaire | Prometheus → Grafana, Wazuh |
| SRV-AD, SRV-AD2, SRV-VEEAM, POSTE-1, POSTE-2 | Microsoft Defender | ✅ temps réel, signatures du jour | Journal *Defender* lu par Wazuh |

---

## 1. Comment ça marche

```mermaid
flowchart LR
    FC["freshclam<br/>(signatures, plusieurs fois par jour)"] --> CD["clamd<br/>signatures en mémoire"]
    F["📄 Fichier ouvert"] --> OA["clamonacc<br/>analyse à l'ouverture"] --> CD
    CRON["Analyse hebdomadaire<br/>dimanche 2 h"] --> CD
    CD -- "virus trouvé" --> Q["Quarantaine<br/>/var/quarantine"]
    CD -- "journaux" --> WZ["Wazuh"]
    CD -- "journaux (Alloy)" --> LK["Loki"]
    M["clamav-metrics.sh<br/>toutes les 5 min"] -- "métriques" --> PR["Prometheus"] --> GR["Grafana"]
```

Le script `clamav-metrics.sh` publie toutes les 5 minutes l'état de l'antivirus (démon actif ? signatures à jour ? résultat de la dernière analyse ?) sous forme de **métriques** lues par Prometheus. Grafana peut ainsi afficher en vert ou en rouge l'état de l'antivirus de chaque serveur.

## 2. Le test : un faux virus détecté

Test réalisé avec le fichier **EICAR** sur SRV-SUPERVISION : **détecté**, mis en **quarantaine**, journalisé, et **visible dans Grafana**.

## 3. Pourquoi Defender sur Windows et pas ClamAV ?

Defender est **intégré à Windows**, mis à jour par Windows Update et protège en temps réel. ClamAV n'offre pas de protection en temps réel sur Windows. Le bon choix est donc : **ClamAV sur Linux, Defender sur Windows**, et Wazuh pour **centraliser** les détections des deux.

La GPO *RedOne - Exclusions antivirus* exclut de l'analyse les dossiers de Veeam, Wazuh et Zabbix : sans cela, l'antivirus ralentirait les sauvegardes et la supervision.

## 4. Mise en place, étape par étape

**Étape 1 – Installer ClamAV sur les serveurs Linux.** `clamav-install.sh` installe le démon `clamd`, active `freshclam` (mise à jour des signatures plusieurs fois par jour), programme une analyse complète chaque dimanche à 2 h, crée le dossier de quarantaine et envoie les journaux à Wazuh. Il a été lancé sur SRV-SUPERVISION, SRV-GLPI, SRV-WAZUH et SRV-ZABBIX.

**Étape 2 – Activer l'analyse en temps réel.** Sur SRV-SUPERVISION, `clamonacc` analyse chaque fichier au moment où il est ouvert, et l'interface graphique ClamUI permet de lancer une analyse sans ligne de commande.

**Étape 3 – Publier l'état de l'antivirus.** `clamav-metrics.sh`, lancé toutes les 5 minutes, écrit l'état de l'antivirus (démon actif, âge des signatures, résultat de la dernière analyse) dans un fichier lu par `node_exporter`. Prometheus le collecte, et `gen_clamav_dashboard.py` génère le tableau de bord Grafana correspondant.

**Étape 4 – Windows.** Les machines Windows gardent Microsoft Defender, intégré et mis à jour par Windows Update. La GPO *RedOne - Exclusions antivirus* (voir [09](../09-Pare-feux-et-certificats/README.md)) évite qu'il ralentisse Veeam, Wazuh et Zabbix.

**Comment vérifier :** déposer le fichier de test EICAR : il doit être détecté, mis en quarantaine et apparaître dans Grafana.

---

## 📸 Preuves

> Toutes les captures sont aussi rassemblées sur une seule page : [captures/README.md](captures/README.md).

### Le tableau de bord ClamAV dans Grafana
![ClamAV dans Grafana](captures/grafana_clamav.jpg)
*État du démon, de la protection en temps réel, des signatures et des analyses. Le test EICAR apparaît comme une détection.*

## 📂 Scripts

| Script | Rôle |
|---|---|
| [`clamav-install.sh`](scripts/clamav-install.sh) | Installe ClamAV sur un serveur Linux : démon, mises à jour, analyse hebdomadaire, journaux vers Wazuh |
| [`clamav-metrics.sh`](scripts/clamav-metrics.sh) | Publie l'état de l'antivirus pour Prometheus (toutes les 5 min) |
| [`gen_clamav_dashboard.py`](scripts/gen_clamav_dashboard.py) | Génère le tableau de bord ClamAV de Grafana |
