# Projet de Programmation Système - Jeu de Dés

Ce projet est un script Shell développé dans le cadre de la validation du module de Programmation Système à l'Université Paris Dauphine - PSL. Il simule un jeu de dés multijoueur en ligne de commande, intégrant une interface textuelle interactive et deux modes de jeu.

## Description du jeu

Le jeu consiste à lancer trois dés pour tenter d'obtenir les combinaisons suivantes :
* **Tris** : Les trois dés ont la même valeur.
* **Paire** : Au moins deux dés ont la même valeur.
* **Échelle** : Les trois dés présentent des valeurs consécutives.

À chaque tour, au plus une seule combinaison peut être validée par le joueur.

## Fonctionnalités

* **Multijoueur** : Prise en charge de 1 à 6 joueurs avec personnalisation des noms.
* **Mode Classique** : La partie se termine dès qu'un joueur a validé les trois combinaisons requises.
* **Mode Limite de tours** : La partie s'arrête après un nombre défini de tours. Les joueurs accumulent des points basés sur la somme de leurs dés, auxquels s'ajoutent des bonus proportionnels à la rareté des combinaisons obtenues.
* **Interface dynamique** : Actualisation de l'écran avec conservation de l'historique du round, tableau des scores en direct, et animation visuelle du brassage des dés via la manipulation du curseur ANSI.
* **Robustesse** : Vérification stricte des saisies utilisateur et purge des tampons d'entrée pour éviter les comportements inattendus liés aux frappes multiples.

## Prérequis et Exécution

Ce script a été conçu pour un environnement Linux (compatible nativement ou via WSL). Le terminal utilisé doit supporter les séquences d'échappement ANSI standard pour l'affichage des couleurs et le positionnement du curseur.

### Lancement

1. Ouvrir un terminal dans le répertoire contenant le script.
2. Rendre le fichier exécutable avec la commande suivante :
```bash
    chmod +x jeu_de_des.sh
```
3. Exécuter le script :
```bash
    ./jeu_de_des.sh
```

## Auteur

* **PerseusShade**
* L2 Mathématiques Informatiques - Université Paris Dauphine - PSL