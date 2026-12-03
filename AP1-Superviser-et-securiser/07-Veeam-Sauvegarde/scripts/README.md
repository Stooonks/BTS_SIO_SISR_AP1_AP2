# Scripts – 07 – Veeam : sauvegarder et savoir restaurer

[⬅ Retour à la fiche du service](../README.md)

Les scripts qui ont configuré ce service. Ils ne contiennent **aucun mot de passe ni aucune clé** : les secrets sont lus sur les serveurs au moment de l'exécution. L'ordre d'utilisation est décrit dans la partie « Mise en place » de la [fiche du service](../README.md).

| Script | Rôle |
|---|---|
| [`srv-setup.ps1`](srv-setup.ps1) | Installe Veeam Agent (empreinte et signature vérifiées) et l'agent Proxmox, déployé par GPO |
| [`srv-veeam-bitlocker.ps1`](srv-veeam-bitlocker.ps1) | Corrige le démarrage, puis chiffre `C:` et `S:` en BitLocker ; clés envoyées dans l'AD |
| [`srv-veeam-copie-truenas.ps1`](srv-veeam-copie-truenas.ps1) | Tâche de copie nocturne vers le TrueNAS |
| [`veeam-status.ps1`](veeam-status.ps1) | Envoie l'état des sauvegardes à Zabbix et à Loki toutes les 15 min |
| [`zabbix-veeam.py`](zabbix-veeam.py) | Crée dans Zabbix les éléments et les déclencheurs Veeam |
