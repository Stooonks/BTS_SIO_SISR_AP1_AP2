# 09 – Pare-feux, certificats et chiffrement : fermer les portes

[⬅ Retour à l'AP1](../README.md)

> **En une phrase :** chaque machine **refuse tout ce qui n'est pas explicitement autorisé**, chaque interface web est en **HTTPS avec un certificat de l'entreprise**, et les données sensibles sont **chiffrées**.

---

## 1. Les pare-feux

```mermaid
flowchart LR
    ADM["Poste d'admin<br/>192.168.100.141"] -- "SSH ✅" --> S
    ZB["SRV-ZABBIX<br/>10.2.1.52"] -- "agent 10050 ✅" --> S
    WZ["SRV-WAZUH"] -- "ordres de réponse active ✅" --> S
    X["Toute autre machine"] -- "❌ refusé et journalisé" --> S
    S["🧱 Serveur Linux<br/>politique : DROP"]
```

| Où | Comment | Vérification |
|---|---|---|
| **4 serveurs Linux** (GLPI, SUPERVISION, WAZUH, ZABBIX) | nftables, politique **drop** : n'entrent que SSH depuis l'administration, l'agent Zabbix depuis SRV-ZABBIX, les flux Wazuh, et le service du serveur (site web, Grafana…) | Prometheus (9090) et Loki (3100) sont **injoignables** depuis le poste d'administration |
| **Machines Windows** | GPO *RedOne - Pare-feu Windows* : 3 profils actifs, connexions entrantes **bloquées**, 3 règles RedOne, paquets rejetés journalisés | `Domain / Private / Public = True / Block` sur toutes les machines |
| **Agents Zabbix Windows** | Port 10050 ouvert **uniquement** pour `10.2.1.52` | Règle « Zabbix Agent 2 (10050) » |
| **Routeur** (AP2) | ACL : SSH seulement depuis `192.168.100.141` et SRV-VEEAM | Voir l'[AP2](../../AP2-Ouvrir-le-reseau/02-Securisation-du-routeur/README.md) |

Extrait de `linux-firewall.sh` :
```bash
tcp dport 22    ip saddr { 192.168.100.141, 192.168.100.2, 10.2.1.0/24 } accept comment "SSH administration"
tcp dport 10050 ip saddr 10.2.1.52 accept comment "Agent Zabbix"
policy drop;   # tout le reste est refusé
```

## 2. L'autorité de certification interne

| | |
|---|---|
| **Nom** | `RedOne-AC-Racine` |
| **Où** | AD CS sur SRV-AD |
| **Clé** | RSA 4096 bits, valable 10 ans |
| **Certificats signés** | GLPI, Zabbix, Grafana, Wazuh |
| **Diffusion** | Le certificat racine est distribué aux postes du domaine : aucun avertissement du navigateur |

**Pourquoi c'est important :** avec un certificat **auto-signé**, le navigateur affiche toujours un avertissement, et l'utilisateur prend l'habitude de cliquer « continuer ». Le jour d'une vraie attaque de l'homme du milieu, il ne verrait pas la différence. Avec l'AC interne, un avertissement signifie **vraiment** qu'il y a un problème.

Vérification : `openssl s_client -connect 192.168.100.210:443 -verify_ip 192.168.100.210` → `Verify return code: 0 (ok)`.

## 3. Le chiffrement des données

| Donnée | Protection |
|---|---|
| Sauvegardes sur SRV-VEEAM | **BitLocker XTS-AES 256** (`C:` avec la puce TPM, `S:` avec déverrouillage automatique) ; clés de récupération dans l'AD |
| Copie sur le TrueNAS | Dataset ZFS **AES-256-GCM** |
| Partages réseau (`Z:`, `Sauvegardes`, `copie-veeam`) | **Chiffrement SMB** obligatoire |
| Interfaces web | **HTTPS** (TLS 1.2 minimum) |

## 4. L'information des utilisateurs

- **Bannière SSH** sur les 4 serveurs Linux : usage professionnel, connexions journalisées, durées de conservation, contact du DPO.
- **Message légal Windows** avant chaque ouverture de session (GPO).

## 📂 Scripts

| Script | Rôle |
|---|---|
| [`linux-firewall.sh`](scripts/linux-firewall.sh) | Pare-feu nftables selon le rôle du serveur |
| [`ad-gpo-firewall.ps1`](scripts/ad-gpo-firewall.ps1) | GPO du pare-feu Windows et des exclusions antivirus |
| [`pki-installer-certificat.sh`](scripts/pki-installer-certificat.sh) | Installe sur un serveur Linux le certificat signé par `RedOne-AC-Racine` |
| [`RedOne-AC-Racine.crt`](scripts/RedOne-AC-Racine.crt) | Certificat public de l'autorité (aucune clé privée) |
| [`ssh-banniere.sh`](scripts/ssh-banniere.sh) | Bannière d'information SSH |
