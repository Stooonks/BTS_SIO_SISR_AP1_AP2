# 02 – Sécuriser le routeur : verrouiller la porte d'entrée

[⬅ Retour à l'AP2](../README.md)

> **En une phrase :** seul l'administrateur, depuis son poste, peut se connecter au routeur, en **SSH chiffré**, avec un **compte nominatif**. Trois erreurs de mot de passe, et le routeur **se bloque**.

| | |
|---|---|
| **Adresse d'administration** | `192.168.100.212` (port G0/0/0, réseau de la salle) |
| **Qui peut se connecter** | le poste d'administration `192.168.100.141`, et SRV-VEEAM `192.168.100.211` pour la sauvegarde ([05](../05-Sauvegarde-de-la-configuration/README.md)) |
| **Fichiers** | [`01-securisation.txt`](01-securisation.txt), [`02-reseau-et-journaux.txt`](02-reseau-et-journaux.txt) |

---

## 1. Ce qui a été fait

```mermaid
flowchart LR
    ADM["💻 Poste d'admin<br/>192.168.100.141"] -- "SSH v2 ✅" --> R
    VE["SRV-VEEAM<br/>192.168.100.211"] -- "SSH par clé ✅<br/>(sauvegarde)" --> R
    X["Tout autre poste"] -- "❌ refusé + journalisé" --> R
    R["📡 R-REDONE<br/>192.168.100.212"]
    R -- "3 échecs en 1 min<br/>→ blocage 2 min" --> W["Wazuh<br/>alerte niveau 12"]
```

| Mesure | Commande | Pourquoi |
|---|---|---|
| Compte nominatif, mot de passe haché | `username admin-fahim privilege 15 algorithm-type scrypt secret …` | On sait qui agit ; le mot de passe ne peut pas être lu |
| Mots de passe de 12 caractères minimum | `security passwords min-length 12` | Recommandation ANSSI et CNIL |
| Mots de passe chiffrés dans la configuration | `service password-encryption` | Rien en clair dans `show running-config` |
| SSH version 2 seulement | `ip ssh version 2` + `transport input ssh` | Plus de Telnet, tout est chiffré |
| ACL d'administration | `ip access-list standard ADMIN-SSH` : `.141` et `.211`, tout le reste refusé **et journalisé** | Seul le poste d'admin peut se connecter |
| Anti force brute | `login block-for 120 attempts 3 within 60` | 3 échecs en 1 minute → plus aucune connexion pendant 2 min |
| Déconnexion automatique | `exec-timeout 5 0` | Une session oubliée se ferme au bout de 5 min |
| Console protégée | `line con 0` → `login local` | Plus de prise de contrôle par simple câble |
| Services inutiles coupés | `no ip http server`, `no ip http secure-server`, `no cdp run`, `no ip source-route` | Moins de portes = moins de risques |
| Ports du switch inutilisés éteints | `shutdown` | Personne ne peut s'y brancher. *(Ils ont ensuite été rallumés comme prises Visiteurs isolées, voir [04](../04-Reseau-Visiteurs/README.md).)* |
| Bannière légale | `banner login` : accès réservé, connexion journalisée, art. 323-1 du Code pénal | Information obligatoire, et dissuasion |
| Journal des modifications | `archive` → `log config` | Chaque commande de configuration est enregistrée **avec son auteur** |

## 2. Le test : une attaque par force brute

3 mauvais mots de passe en SSH depuis le poste d'administration :

```
16:37  Wazuh 4724  niv 9   Cisco IOS: Failed login to the router  [user: admin-fahim] [Source: 192.168.100.141]
16:37  Wazuh 4724  niv 9   Cisco IOS: Failed login to the router
16:37  Wazuh 4724  niv 9   Cisco IOS: Failed login to the router
16:37  Wazuh 100120 niv 12 RedOne : attaque par force brute sur le routeur R-REDONE, connexions bloquées
```

Le routeur s'est bloqué, et **Wazuh a levé une alerte critique en moins d'une seconde**. Depuis le poste d'administration, seul le port 22 (SSH) répond ; les ports 23 (Telnet), 80 et 443 sont fermés.

---

## 3. Mise en place, étape par étape

L'ordre des opérations compte : on ne coupe jamais l'accès qu'on utilise avant d'avoir vérifié le nouveau.

**Étape 1 – Par la console, créer le compte et activer SSH.** Création du compte nominatif `admin-fahim` avec un mot de passe haché (scrypt), du nom de domaine et des clés RSA nécessaires à SSH, puis activation de SSH version 2.

**Étape 2 – Restreindre l'administration.** Création de l'ACL `ADMIN-SSH`, qui n'autorise que le poste d'administration (`192.168.100.141`) et, plus tard, SRV-VEEAM (`.211`) ; toute autre tentative est refusée et journalisée. L'ACL est appliquée aux lignes d'accès à distance, qui n'acceptent plus que SSH.

**Étape 3 – Tester avant de fermer.** Connexion en SSH depuis le poste d'administration avec le nouveau compte. Ce n'est qu'après ce test que la console est elle aussi protégée par le compte local.

**Étape 4 – Durcir.** Ajout de l'anti force brute (`login block-for`), de la déconnexion automatique, de la longueur minimale des mots de passe ; coupure de l'interface web, de CDP et du routage par la source ; extinction des ports inutilisés ; bannière légale ; journal des modifications (`archive` → `log config`).

**Étape 5 – Enregistrer.** `copy running-config startup-config` pour que la configuration survive à un redémarrage. Les commandes exactes sont dans `01-securisation.txt` et `02-reseau-et-journaux.txt`.

**Comment vérifier :** depuis le poste d'administration, seul le port 22 répond ; trois mauvais mots de passe bloquent le routeur deux minutes et déclenchent l'alerte Wazuh 100120.

