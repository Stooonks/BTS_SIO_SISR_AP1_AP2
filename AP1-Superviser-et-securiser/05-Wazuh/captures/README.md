# Captures – 05 – Wazuh : détecter les attaques… et les bloquer

[⬅ Retour à la fiche du service](../README.md)

Les 9 captures de ce dossier, à la suite, avec ce qu'elles montrent.

---

## 1. Vue d'ensemble de Wazuh

![Vue d'ensemble Wazuh](wazuh_01_vue_ensemble.jpg)

---

## 2. Les agents

![Agents Wazuh](wazuh_02_agents.jpg)

*Capture du 26/11/2026 : 2 agents à cette date. Depuis le 03/12/2026, 9 agents sont actifs (tous les serveurs et les deux postes).*

---

## 3. Alertes de niveau 10 (attaques probables)

![Alertes niveau 10](wazuh_03_alertes_niveau10.jpg)

---

## 4. Alerte critique de niveau 15

![Alerte niveau 15](wazuh_04_alerte_critique_niveau15.jpg)

*Une force brute suivie d'une création de compte : le scénario typique d'un attaquant qui a réussi à entrer et s'installe. C'est le niveau le plus grave.*

---

## 5. Surveillance de l'intégrité des fichiers (FIM)

![Intégrité des fichiers](wazuh_05_integrite_fichiers.jpg)

---

## 6. Conformité CIS de SRV-AD

![Conformité CIS](wazuh_06_conformite_cis_srv-ad.jpg)

---

## 7. Correspondance MITRE ATT&CK

![MITRE ATT&CK](wazuh_07_mitre_attack.jpg)

*Chaque alerte est rangée dans une technique d'attaque connue : on sait tout de suite à quel type d'attaque on a affaire.*

---

## 8. Les alertes Wazuh dans Grafana

![Wazuh dans Grafana](grafana_soc_04_wazuh.jpg)

---

## 9. Les règles les plus déclenchées

![Règles Wazuh dans Grafana](grafana_soc_05_wazuh_regles.jpg)
