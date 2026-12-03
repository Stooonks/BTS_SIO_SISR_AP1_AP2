# Scripts – 01 – Active Directory : qui a le droit de faire quoi

[⬅ Retour à la fiche du service](../README.md)

Les scripts qui ont configuré ce service. Ils ne contiennent **aucun mot de passe ni aucune clé** : les secrets sont lus sur les serveurs au moment de l'exécution. L'ordre d'utilisation est décrit dans la partie « Mise en place » de la [fiche du service](../README.md).

| Script | Rôle |
|---|---|
| [`ad-roles.ps1`](ad-roles.ps1) | Crée les OU et les groupes GG_ / DL_ (AGDLP) |
| [`ad-partage.ps1`](ad-partage.ps1) | Crée l'arborescence `C:\Partages` et ses droits NTFS |
| [`ad-smb.ps1`](ad-smb.ps1) | Crée le partage, active l'énumération basée sur l'accès et le chiffrement SMB |
| [`ad-strict.ps1`](ad-strict.ps1) | Accès strict : chaque service ne voit que ses dossiers |
| [`ad-docs.ps1`](ad-docs.ps1) | Dépose les documents de démonstration (charte informatique…) |
| [`ad-gpo.ps1`](ad-gpo.ps1) | GPO du lecteur Z: |
| [`ad-wallpapers.ps1`](ad-wallpapers.ps1) · [`ad-gpo-wallpaper.ps1`](ad-gpo-wallpaper.ps1) | Génère les fonds d'écran et les GPO filtrées par groupe |
| [`ad-rgpd.ps1`](ad-rgpd.ps1) | Mots de passe, verrouillage, message légal, dernier utilisateur masqué |
| [`ad-gpo-bitlocker.ps1`](ad-gpo-bitlocker.ps1) | GPO qui enregistre les clés BitLocker dans l'AD |
