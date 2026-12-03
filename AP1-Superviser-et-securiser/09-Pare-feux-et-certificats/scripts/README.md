# Scripts – 09 – Pare-feux, certificats et chiffrement : fermer les portes

[⬅ Retour à la fiche du service](../README.md)

Les scripts qui ont configuré ce service. Ils ne contiennent **aucun mot de passe ni aucune clé** : les secrets sont lus sur les serveurs au moment de l'exécution. L'ordre d'utilisation est décrit dans la partie « Mise en place » de la [fiche du service](../README.md).

| Script | Rôle |
|---|---|
| [`linux-firewall.sh`](linux-firewall.sh) | Pare-feu nftables selon le rôle du serveur |
| [`ad-gpo-firewall.ps1`](ad-gpo-firewall.ps1) | GPO du pare-feu Windows et des exclusions antivirus |
| [`pki-installer-certificat.sh`](pki-installer-certificat.sh) | Installe sur un serveur Linux le certificat signé par `RedOne-AC-Racine` |
| [`RedOne-AC-Racine.crt`](RedOne-AC-Racine.crt) | Certificat public de l'autorité (aucune clé privée) |
| [`ssh-banniere.sh`](ssh-banniere.sh) | Bannière d'information SSH |
