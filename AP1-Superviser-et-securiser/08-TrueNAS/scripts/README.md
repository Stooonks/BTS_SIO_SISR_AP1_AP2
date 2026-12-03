# Scripts – 08 – TrueNAS : la deuxième copie, chiffrée et protégée

[⬅ Retour à la fiche du service](../README.md)

Les scripts qui ont configuré ce service. Ils ne contiennent **aucun mot de passe ni aucune clé** : les secrets sont lus sur les serveurs au moment de l'exécution. L'ordre d'utilisation est décrit dans la partie « Mise en place » de la [fiche du service](../README.md).

| Script | Rôle |
|---|---|
| [`truenas-smb.py`](truenas-smb.py) | Crée le partage SMB `copie-veeam` et le compte de service |
| [`truenas-chiffrement.py`](truenas-chiffrement.py) | Crée le dataset chiffré AES-256-GCM et impose le chiffrement SMB |
