# Scripts – 03 – Zabbix : savoir à chaque instant si les machines vont bien

[⬅ Retour à la fiche du service](../README.md)

Les scripts qui ont configuré ce service. Ils ne contiennent **aucun mot de passe ni aucune clé** : les secrets sont lus sur les serveurs au moment de l'exécution. L'ordre d'utilisation est décrit dans la partie « Mise en place » de la [fiche du service](../README.md).

| Script | Rôle |
|---|---|
| [`zabbix-setup.sh`](zabbix-setup.sh) | Installe le serveur Zabbix 7.0 LTS |
| [`zabbix-config.py`](zabbix-config.py) | Crée par l'API les groupes, les hôtes, les modèles et les scénarios web |
| [`zabbix-carte.py`](zabbix-carte.py) | Dessine la carte de l'infrastructure et la page d'accueil |
| [`zabbix-agent-linux.sh`](zabbix-agent-linux.sh) | Installe l'agent sur un serveur Linux |
| [`zabbix-agent-win.ps1`](zabbix-agent-win.ps1) | Installe l'agent sur une machine Windows (déposé dans NETLOGON), après vérification de la signature de l'installateur |
| [`zabbix-rgpd.py`](zabbix-rgpd.py) | Durées de conservation, compte invité, politique de mots de passe |
