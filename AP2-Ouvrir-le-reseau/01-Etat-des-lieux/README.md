# 01 – État des lieux : le routeur tel qu'il était au départ

[⬅ Retour à l'AP2](../README.md)

> **En une phrase :** avant de toucher à quoi que ce soit, on relève la configuration d'origine du routeur. Constat : **aucune protection**.

| | |
|---|---|
| **Équipement** | Routeur Cisco **C1111-4P** (4 ports de switch intégrés + 2 ports routés), IOS-XE **16.8** |
| **Accès** | par le **câble console** (USB, 9600 bauds), avec [`console-cisco.ps1`](../outils-console/console-cisco.ps1) |
| **Relevé** | [`00-etat-des-lieux-avant.txt`](00-etat-des-lieux-avant.txt) : `show version`, `show running-config`, `show ip ssh` |

## Ce qu'on a trouvé

| Constat | Risque | Corrigé dans |
|---|---|---|
| **Aucun mot de passe**, ni en console ni en mode privilégié | Quiconque branche un câble prend le contrôle total du routeur | [02](../02-Securisation-du-routeur/README.md) |
| SSH désactivé, aucun compte | Pas d'administration à distance sécurisée, aucune trace de qui fait quoi | [02](../02-Securisation-du-routeur/README.md) |
| Interface web HTTP/HTTPS active | Une porte d'entrée inutile de plus | [02](../02-Securisation-du-routeur/README.md) |
| Aucun journal envoyé, aucune supervision | Une attaque ou une panne passerait inaperçue | [03](../03-Supervision-du-routeur/README.md) |
| **Horloge fausse de 18 min** | Les journaux seraient mal datés : impossible de reconstituer une attaque | [03](../03-Supervision-du-routeur/README.md) |
| Aucune sauvegarde de la configuration | Un routeur détruit = toute la configuration à refaire de mémoire | [05](../05-Sauvegarde-de-la-configuration/README.md) |
