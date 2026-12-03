# Scripts – 03 – Superviser le routeur : le raccorder aux outils de l'AP1

[⬅ Retour à la fiche du service](../README.md)

Les scripts qui ont configuré ce service. Ils ne contiennent **aucun mot de passe ni aucune clé** : les secrets sont lus sur les serveurs au moment de l'exécution. L'ordre d'utilisation est décrit dans la partie « Mise en place » de la [fiche du service](../README.md).

| Fichier | Rôle |
|---|---|
| [`scripts/zabbix-routeur.py`](zabbix-routeur.py) | Crée l'hôte R-REDONE dans Zabbix (modèle Cisco IOS by SNMP) |
| [`scripts/zabbix-vues.py`](zabbix-vues.py) | Tableau de bord du routeur dans Zabbix |
| [`scripts/gen_routeur_dashboard.py`](gen_routeur_dashboard.py) → [`redone-routeur.json`](redone-routeur.json) | Génère le tableau de bord Grafana du routeur |
