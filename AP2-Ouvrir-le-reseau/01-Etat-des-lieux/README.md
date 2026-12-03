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

## Mise en place, étape par étape

**Étape 1 – Se connecter au routeur.** Le routeur n'ayant encore aucune adresse ni aucun accès réseau, la seule porte d'entrée est le **câble console** (USB, 9600 bauds). Le script [`console-cisco.ps1`](../outils-console/console-cisco.ps1) ouvre cette liaison depuis le poste d'administration.

**Étape 2 – Relever la configuration d'origine.** Les commandes `show version` (modèle, version d'IOS-XE), `show running-config` (configuration en cours) et `show ip ssh` (état de SSH) ont été lancées, et leur résultat archivé dans `00-etat-des-lieux-avant.txt`.

**Étape 3 – Analyser les risques.** Chaque constat a été associé à son risque et à l'étape qui le corrige (tableau ci-dessus). Cet état des lieux sert de point de comparaison : il permet de montrer ce qui a changé.

