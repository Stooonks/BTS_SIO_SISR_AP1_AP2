# 04 – Le réseau Visiteurs : ouvrir Internet sans ouvrir le réseau RedOne

[⬅ Retour à l'AP2](../README.md)

> **En une phrase :** un visiteur qui se branche sur une prise du routeur reçoit une adresse et accède à **Internet**, mais il ne peut **rien** atteindre du réseau RedOne. Chacune de ses connexions est **journalisée et gardée un an**, comme la loi l'impose.

| | Prise routée | Prises du switch |
|---|---|---|
| **Ports** | G0/0/1 | G0/1/0 à G0/1/3 (4 prises) |
| **Réseau** | `10.2.3.0/24` | **VLAN 150** (le VLAN Visiteurs du cahier des charges) – `10.2.4.0/24` |
| **Passerelle** | `10.2.3.1` | `10.2.4.1` |
| **Adresses distribuées (DHCP)** | `.20` à `.254`, bail de 4 h | `.20` à `.254`, bail de 4 h |
| **DNS donnés aux visiteurs** | `10.2.1.10` (SRV-AD), `192.168.100.1` (pfSense) | idem |

Règle du cahier des charges RedOne : *« le VLAN Visiteurs accède **uniquement** aux serveurs DNS et DHCP et à Internet »*.

---

## 1. Comment ça marche

```mermaid
flowchart LR
    V["💻 Visiteur<br/>10.2.4.20"] -- "1. DHCP : adresse, passerelle, DNS" --> R
    R{"📡 R-REDONE<br/>ACL VISITEURS-IN"}
    R -- "2. ✅ DNS 10.2.1.10 autorisé" --> AD["SRV-AD (DNS)"]
    R -- "3. ❌ 10.x / 172.16-31.x / 192.168.x<br/>bloqué + journalisé" --> RED["Réseau RedOne"]
    R -- "4. ✅ NAT : sort avec l'IP du routeur" --> I(("🌐 Internet"))
    R -. "chaque connexion journalisée" .-> L["Loki : 1 an (L34-1)<br/>Wazuh : alertes 100123 / 100124"]
```

## 2. L'ACL `VISITEURS-IN`, ligne par ligne

```
permit udp any any eq bootps                    ! DHCP : obtenir une adresse
permit icmp any host 10.2.3.1 echo              ! pouvoir pinger sa passerelle (diagnostic)
permit udp any host 10.2.1.10 eq domain         ! DNS de l'AD : autorisé
permit tcp any host 10.2.1.10 eq domain
permit udp any host 192.168.100.1 eq domain     ! DNS du pfSense : autorisé
deny   ip any 10.0.0.0 0.255.255.255 log        ! réseaux internes : INTERDITS et journalisés
deny   ip any 172.16.0.0 0.15.255.255 log
deny   ip any 192.168.0.0 0.0.255.255 log
permit ip any any                               ! tout le reste = Internet : autorisé
```

**L'astuce :** au lieu de lister Internet (impossible), on **interdit tous les réseaux privés** (les trois plages réservées aux réseaux internes), puis on autorise le reste. Tout ce qui reste est forcément Internet.

## 3. Les tests

Sur un PC branché sur une prise Visiteurs :

| Test | Résultat |
|---|---|
| Adresse reçue | ✅ `10.2.4.20` (DHCP du routeur) |
| `ping 8.8.8.8`, navigation web | ✅ Internet fonctionne (NAT) |
| `nslookup google.fr` | ✅ le DNS de l'AD répond |
| `ping 10.2.1.10` (AD), accès à GLPI | ❌ **bloqué**, journalisé, alerte Wazuh 100123 |

## 4. Tracer : qui est passé par la frontière ?

- `ip nat log translations syslog` : chaque connexion d'un visiteur vers Internet est journalisée (IP du visiteur, destination, heure).
- Ces journaux partent vers SRV-SUPERVISION (rsyslog → Alloy → Loki) et sont **conservés 1 an** (règle de conservation dédiée `{job="routeur"}` : 8760 h). Les autres journaux restent à 30 jours (RGPD).
- Grafana affiche les **appareils visiteurs** (IP, nombre de connexions, tentatives bloquées) et le **journal de leurs connexions**.

Les tentatives bloquées (167 pour le PC de test) viennent surtout de Windows, qui cherche automatiquement les autres machines du réseau local : c'est la preuve que l'isolement fonctionne.

## 5. Les choix et leurs limites

| Choix | Pourquoi |
|---|---|
| **Réseau ouvert mais isolé** | Un réseau invité n'authentifie pas les appareils : sa sécurité vient de l'**isolement** et de la **traçabilité**. |
| VLAN **150** | C'est le numéro du VLAN Visiteurs dans le cahier des charges RedOne. |
| Bail DHCP de **4 h** | Une visite dure quelques heures : les adresses se libèrent vite. |
| Filtrage par adresse MAC (*port-security*) | Prévu dans [`08-visiteurs-switch.txt`](08-visiteurs-switch.txt), mais **refusé par le switch intégré du C1111** : absent de la configuration finale. |
| Première version (VLAN 202) | Remplacée par G0/0/1 et le VLAN 150 : voir [`05-visiteurs-ancienne-version.txt`](05-visiteurs-ancienne-version.txt). |

## 6. Mise en place, étape par étape

**Étape 1 – Adresser les deux réseaux.** Le port routé G0/0/1 reçoit l'adresse `10.2.3.1/24`. Les 4 ports du switch intégré sont placés dans le VLAN 150, dont l'interface virtuelle reçoit `10.2.4.1/24`.

**Étape 2 – Distribuer les adresses.** Deux pools DHCP sont créés sur le routeur (adresses `.20` à `.254`, bail de 4 heures), qui donnent aussi la passerelle et les serveurs DNS (SRV-AD et pfSense). Les adresses `.1` à `.19` sont exclues pour rester libres.

**Étape 3 – Sortir sur Internet.** Le NAT avec surcharge (PAT) traduit les adresses des visiteurs en l'adresse du routeur sur G0/0/0 : les réseaux visiteurs sont marqués *inside*, G0/0/0 *outside*.

**Étape 4 – Isoler.** L'ACL `VISITEURS-IN` (détaillée ci-dessus) est appliquée en entrée des deux réseaux visiteurs : tout paquet d'un visiteur est contrôlé dès qu'il entre dans le routeur.

**Étape 5 – Tracer.** `ip nat log translations syslog` journalise chaque connexion d'un visiteur vers Internet. Ces journaux partent vers Loki, où une règle de conservation dédiée les garde un an.

**Comment vérifier :** brancher un PC sur une prise Visiteurs, puis faire les tests du tableau « Les tests » ci-dessus.

---

## 📸 Preuves

> Toutes les captures sont aussi rassemblées sur une seule page : [captures/README.md](captures/README.md).

### Le réseau Visiteurs dans Grafana
![Réseau Visiteurs dans Grafana](captures/03_visiteurs.jpg)
*Appareils visiteurs connectés, tentatives bloquées vers le réseau interne, et journal de leurs connexions vers Internet.*

## 📂 Fichiers

| Fichier | Rôle |
|---|---|
| [`07-visiteurs-g001.txt`](07-visiteurs-g001.txt) | Réseau Visiteurs sur le port routé G0/0/1 (`10.2.3.0/24`) : DHCP, NAT, ACL |
| [`08-visiteurs-switch.txt`](08-visiteurs-switch.txt) | Les 4 prises du switch en VLAN 150 (`10.2.4.0/24`), journal des connexions |
| [`05-visiteurs-ancienne-version.txt`](05-visiteurs-ancienne-version.txt) | Première version (VLAN 202), remplacée |
