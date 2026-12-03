# Captures – 07 – Veeam : sauvegarder et savoir restaurer

[⬅ Retour à la fiche du service](../README.md)

Les 2 captures de ce dossier, à la suite, avec ce qu'elles montrent.

---

## 1. Restauration d'un fichier avec Veeam

![Restauration Veeam](veeam_restauration_01.png)

*Le Backup Browser de Veeam : on choisit la date, on navigue jusqu'au fichier, clic droit → Restore.*

---

## 2. Les sauvegardes dans Grafana

![Sauvegardes Veeam dans Grafana](grafana_veeam_01.jpg)

*Résultat de la dernière sauvegarde, âge, nombre de points, espace libre du dépôt, état de la copie TrueNAS. Capture du 26/11/2026, prise juste après la première sauvegarde de SRV-AD : SRV-AD2 n'avait pas encore été sauvegardé, et les agents Zabbix Windows n'étaient pas installés. Les deux sont réglés depuis le 03/12/2026.*
