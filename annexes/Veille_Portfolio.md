# Veille technologique et portfolio

## Sujet de veille : la cybersécurité

La cybersécurité est le fil rouge des deux AP : superviser, détecter et sauvegarder (AP1), puis ouvrir le réseau sans s'exposer (AP2).

**Sources suivies :** ANSSI (ssi.gouv.fr), CNIL (cnil.fr), communiqués officiels des organismes touchés, presse spécialisée.

| Date | Sujet | Ce qui s'est passé | Leçon pour mon métier | Lien avec les AP |
|---|---|---|---|---|
| Avril 2026 | **ANTS / France Titres** : faille IDOR | En modifiant un identifiant dans une requête, on accédait au dossier d'un autre usager : 11,7 millions de comptes exposés. | Le contrôle d'accès doit être vérifié à chaque requête, côté serveur. | Droits AGDLP de l'AD : on vérifie qui a le droit, groupe par groupe (AP1). |
| Février 2026 | **Cegedim Santé** : données de 15 millions de patients exposées | Un logiciel médical attaqué ; la CNIL prévenue avec plusieurs semaines de retard alors que le RGPD impose 72 h. | La rapidité de notification compte autant que la correction. | RedOne héberge des données de santé : PRA, registre RGPD et notification (AP1). |
| 2026 | **NIS2 et loi Résilience** | Plus de 15 000 entités françaises concernées ; mesures clés : MFA sur les comptes à privilèges, segmentation réseau, notification d'incident en 24 h, audit des sous-traitants. | Pour un prestataire informatique, la sécurité des clients devient une exigence contractuelle. | Segmentation et réseau Visiteurs isolé (AP2), journalisation et alertes (AP1). |
| Janvier 2026 | **OFII** : 2,1 millions de dossiers volés | Une part importante des fuites passe par les fournisseurs et les accès tiers. | Il faut limiter et auditer les accès des prestataires, ceux de l'informatique compris. | Comptes de service à droits minimaux, ACL d'administration du routeur (AP1, AP2). |

Sources détaillées : voir la section *Veille* du portfolio.

## Portfolio

- Lien du portfolio : https://fahim.beneddif.dpdns.org
- Tableau de synthèse E5 : https://fahim.beneddif.dpdns.org/documents/E5_Tableau_synthese_BENEDDIF_Fahim.pdf
- Fiche E6, réalisation n° 1 (AP1) : https://fahim.beneddif.dpdns.org/documents/E6_AP1_Superviser_securiser_BENEDDIF_Fahim.pdf
- Fiche E6, réalisation n° 2 (AP2) : https://fahim.beneddif.dpdns.org/documents/E6_AP2_Ouvrir_le_reseau_BENEDDIF_Fahim.pdf
