# Scripts – 04 – Grafana, Prometheus et Loki : tout voir sur un seul écran

[⬅ Retour à la fiche du service](../README.md)

Les scripts qui ont configuré ce service. Ils ne contiennent **aucun mot de passe ni aucune clé** : les secrets sont lus sur les serveurs au moment de l'exécution. L'ordre d'utilisation est décrit dans la partie « Mise en place » de la [fiche du service](../README.md).

| Script | Rôle |
|---|---|
| [`prometheus.yml`](prometheus.yml) · [`redone-alerts.yml`](redone-alerts.yml) | Cibles surveillées par Prometheus et règles d'alerte |
| [`loki-config.yml`](loki-config.yml) | Stockage des journaux et durées de conservation |
| [`config.alloy`](config.alloy) | Collecte des journaux : Wazuh, Veeam, routeur, ClamAV |
| [`gen_dashboard.py`](gen_dashboard.py) → [`redone-soc.json`](redone-soc.json) | Génère le centre de supervision sécurité |
| [`gen_zabbix_dashboard.py`](gen_zabbix_dashboard.py) → [`redone-zabbix.json`](redone-zabbix.json) | Génère le tableau de bord Zabbix |
| [`redone-overview.json`](redone-overview.json) | Vue d'ensemble Prometheus |
| [`https-rgpd.sh`](https-rgpd.sh) | HTTPS et durcissement de Grafana (et de Zabbix) |
