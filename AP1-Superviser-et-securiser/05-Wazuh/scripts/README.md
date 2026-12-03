# Scripts – 05 – Wazuh : détecter les attaques… et les bloquer

[⬅ Retour à la fiche du service](../README.md)

Les scripts qui ont configuré ce service. Ils ne contiennent **aucun mot de passe ni aucune clé** : les secrets sont lus sur les serveurs au moment de l'exécution. L'ordre d'utilisation est décrit dans la partie « Mise en place » de la [fiche du service](../README.md).

| Script | Rôle |
|---|---|
| [`wazuh-harden.sh`](wazuh-harden.sh) | Configuration et durcissement du manager |
| [`agent-groups.sh`](agent-groups.sh) | Groupes d'agents et ce que chacun surveille |
| [`local_rules.xml`](local_rules.xml) | Les 11 règles RedOne |
| [`wazuh-active-response.sh`](wazuh-active-response.sh) · [`redone-nft-drop`](redone-nft-drop) | Réponse active : blocage de l'attaquant |
| [`wazuh-agent-win.ps1`](wazuh-agent-win.ps1) | Installe l'agent sur une machine Windows (déposé dans NETLOGON) |
| [`cis-harden.sh`](cis-harden.sh) | Durcissement CIS (score 44 % → 53 %) |
| [`wazuh-rgpd.sh`](wazuh-rgpd.sh) | Conservation 180 jours et minimisation du FIM |
| [`wazuh-backfill.py`](wazuh-backfill.py) | Rejoue l'historique des alertes dans Loki |
| [`ad-wtests.ps1`](ad-wtests.ps1) · [`ad-wtests2.ps1`](ad-wtests2.ps1) | Active l'audit Windows et rejoue les attaques de test sur l'AD |
