# Scripts – 05 – Sauvegarder la configuration du routeur

[⬅ Retour à la fiche du service](../README.md)

Les scripts qui ont configuré ce service. Ils ne contiennent **aucun mot de passe ni aucune clé** : les secrets sont lus sur les serveurs au moment de l'exécution. L'ordre d'utilisation est décrit dans la partie « Mise en place » de la [fiche du service](../README.md).

| Fichier | Rôle |
|---|---|
| [`scripts/sauvegarde-routeur.ps1`](sauvegarde-routeur.ps1) | Tâche de SRV-VEEAM : récupère la configuration, garde l'historique, prévient Zabbix |
