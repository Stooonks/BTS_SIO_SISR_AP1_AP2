# 05 – Sauvegarder la configuration du routeur

[⬅ Retour à l'AP2](../README.md)

> **En une phrase :** plusieurs fois par jour, SRV-VEEAM **vient chercher** la configuration du routeur en SSH. Il garde une nouvelle version **seulement si elle a changé**, et elle part ensuite sur le TrueNAS avec toutes les autres sauvegardes.

| Élément | Choix |
|---|---|
| **Principe** | SRV-VEEAM (`192.168.100.211`) se connecte au routeur et lit `show running-config` |
| **Quand** | tous les jours à 3 h 30, puis toutes les 4 h |
| **Authentification** | compte `svc-sauvegarde` du routeur, **par clé SSH** : aucun mot de passe stocké nulle part |
| **Stockage** | `S:\Sauvegardes\Routeur-R-REDONE\R-REDONE_<date>.cfg`, gardé 90 jours, **nouvelle version seulement si la configuration a changé** |
| **Copie** | le dossier est dans le dépôt de sauvegarde : il part chaque nuit sur le TrueNAS (règle 3-2-1, voir l'[AP1](../../AP1-Superviser-et-securiser/07-Veeam-Sauvegarde/README.md)) |
| **Supervision** | résultat envoyé à Zabbix ; alerte si échec ou plus de 26 h sans sauvegarde |
| **Restauration** | `copy scp: bootflash:` puis `configure replace bootflash:R-REDONE_<date>.cfg` |

## Comment ça marche

```mermaid
sequenceDiagram
    participant V as SRV-VEEAM (tâche planifiée)
    participant R as R-REDONE
    participant S as S:\Sauvegardes
    participant Z as Zabbix
    V->>R: SSH par clé (compte svc-sauvegarde)
    R-->>V: show running-config
    V->>V: compare avec la dernière version
    alt configuration modifiée
        V->>S: R-REDONE_2026-11-27_0946.cfg
    else inchangée
        V->>V: rien à écrire
    end
    V->>Z: résultat (OK / échec)
    Note over S: copié chaque nuit sur le TrueNAS
```

**Constaté :** 4 exécutions dans la nuit → « configuration inchangée » ; le matin, après l'ajout du réseau Visiteurs → nouvelle version créée automatiquement.

**Pourquoi c'est SRV-VEEAM qui vient chercher, et pas le routeur qui envoie ?** Le routeur n'a ainsi **aucun mot de passe** de serveur à connaître. Et le compte de sauvegarde ne fonctionne qu'avec la clé privée de SRV-VEEAM, depuis l'adresse de SRV-VEEAM (ACL `ADMIN-SSH`).

## Mise en place, étape par étape

**Étape 1 – Créer la clé.** Une paire de clés SSH est créée sur SRV-VEEAM. La clé privée reste sur SRV-VEEAM ; seule la clé publique est copiée sur le routeur.

**Étape 2 – Créer le compte de sauvegarde.** `06-compte-sauvegarde.txt` crée sur le routeur le compte `svc-sauvegarde`, qui ne s'authentifie que par cette clé, et ajoute l'adresse de SRV-VEEAM à l'ACL `ADMIN-SSH`.

**Étape 3 – Programmer la récupération.** `scripts/sauvegarde-routeur.ps1` est une tâche planifiée de SRV-VEEAM (3 h 30, puis toutes les 4 heures). Elle se connecte au routeur, lit sa configuration, la compare à la dernière version enregistrée et n'en crée une nouvelle, datée, que si elle a changé. Les versions de plus de 90 jours sont supprimées.

**Étape 4 – Superviser.** Le résultat de chaque exécution est envoyé à Zabbix, qui alerte en cas d'échec ou si aucune sauvegarde n'a réussi depuis 26 heures.

**Étape 5 – Restaurer, si besoin.** Copier la version voulue sur le routeur (`copy scp: bootflash:`), puis `configure replace bootflash:R-REDONE_<date>.cfg` : le routeur remplace toute sa configuration par celle de la sauvegarde.

---

## 📸 Preuves

> Toutes les captures sont aussi rassemblées sur une seule page : [captures/README.md](captures/README.md).

### Sauvegarde de la configuration et problèmes Zabbix du routeur
![Sauvegarde de la configuration](captures/04_sauvegarde_config.jpg)
*Dernière sauvegarde, versions conservées, et problèmes Zabbix du routeur.*

## 📂 Fichiers

| Fichier | Rôle |
|---|---|
| [`06-compte-sauvegarde.txt`](06-compte-sauvegarde.txt) | Crée le compte `svc-sauvegarde` (clé SSH de SRV-VEEAM) et l'ajoute à l'ACL |
| [`scripts/sauvegarde-routeur.ps1`](scripts/sauvegarde-routeur.ps1) | Tâche de SRV-VEEAM : récupère la configuration, garde l'historique, prévient Zabbix |
