# Scripts – 06 – ClamAV (et Defender) : l'antivirus sur toutes les machines

[⬅ Retour à la fiche du service](../README.md)

Les scripts qui ont configuré ce service. Ils ne contiennent **aucun mot de passe ni aucune clé** : les secrets sont lus sur les serveurs au moment de l'exécution. L'ordre d'utilisation est décrit dans la partie « Mise en place » de la [fiche du service](../README.md).

| Script | Rôle |
|---|---|
| [`clamav-install.sh`](clamav-install.sh) | Installe ClamAV sur un serveur Linux : démon, mises à jour, analyse hebdomadaire, journaux vers Wazuh |
| [`clamav-metrics.sh`](clamav-metrics.sh) | Publie l'état de l'antivirus pour Prometheus (toutes les 5 min) |
| [`gen_clamav_dashboard.py`](gen_clamav_dashboard.py) | Génère le tableau de bord ClamAV de Grafana |
