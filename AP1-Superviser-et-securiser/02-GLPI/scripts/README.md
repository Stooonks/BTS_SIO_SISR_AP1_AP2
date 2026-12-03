# Scripts – 02 – GLPI : connaître son parc et gérer les incidents

[⬅ Retour à la fiche du service](../README.md)

Les scripts qui ont configuré ce service. Ils ne contiennent **aucun mot de passe ni aucune clé** : les secrets sont lus sur les serveurs au moment de l'exécution. L'ordre d'utilisation est décrit dans la partie « Mise en place » de la [fiche du service](../README.md).

| Script | Rôle |
|---|---|
| [`install.sh`](install.sh) | Installe GLPI 12.0.2 : base de données, Apache sur `/public`, durcissement, tâches automatiques |
| [`config.sql`](config.sql) | Annuaire LDAP vers l'Active Directory |
| [`referentiel.sql`](referentiel.sql) | Lieux, groupes, catégories et règles propres à RedOne |
| [`glpi-backup.sh`](glpi-backup.sh) | Sauvegarde nocturne (base, configuration, images, plugins), 7 jours |
| [`gw-admin.sh`](gw-admin.sh) | Passerelle d'administration restreinte : seul le poste `192.168.100.141` peut la traverser vers le VLAN 200 |
