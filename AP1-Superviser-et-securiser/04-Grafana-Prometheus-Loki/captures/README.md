# Captures – 04 – Grafana, Prometheus et Loki : tout voir sur un seul écran

[⬅ Retour à la fiche du service](../README.md)

Les 3 captures de ce dossier, à la suite, avec ce qu'elles montrent.

---

## 1. Le centre de supervision sécurité (page d'accueil)

![Centre de supervision sécurité](grafana_soc_01_vue_ensemble.jpg)

*La première ligne répond à « est-ce que tout va bien ? » en 10 secondes : vert = rien à faire, orange = à surveiller, rouge = intervenir.*

---

## 2. La santé des serveurs

![Santé des serveurs](grafana_soc_02_serveurs.jpg)

*CPU, mémoire et disque de chaque serveur Linux (Prometheus). Les lignes pointillées sont les seuils d'alerte.*

---

## 3. Le tableau de bord Zabbix dans Grafana

![Zabbix dans Grafana](grafana_zabbix_01.jpg)

*Grafana affiche les données de Zabbix : disponibilité des machines, ping, sauvegardes.*
