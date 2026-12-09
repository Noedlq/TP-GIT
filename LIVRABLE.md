# Git A3 · Contrôle des sauvegardes d’Inscriptions

- URL de notre dépôt GitHub public : https://github.com/Noedlq/TP-GIT
- Participant 1 · Nom : Delquié · Prénom : Noé · Compte GitHub : NoeDlq
- Participant 2 · Nom : Bouillard · Prénom : Romain · Compte GitHub : ItsTrixi

## Partie 1 · Version figée à 11 h 50

### Q1 · Travail avec l’IA

- demande : on a donne a l'ia (claude) le sujet, le depot de base et ce livrable, et on lui a demande de modifier `scripts/verifier-sauvegardes.sh` et d'ecrire un fichier de test pour les 3 journaux de restauration.
- contrainte donnee : garder les 3 arguments existants (tests historiques portail et connexion toujours verts) et accepter un 4e argument facultatif, le journal des restaurations. GO seulement si toutes les sauvegardes attendues sont OK et si la restauration d'inscriptions est OK pour l'identifiant exact de sa derniere sauvegarde. sinon STOP avec la raison dans le rapport.
- proposition retenue : le script garde l'identifiant de la derniere sauvegarde d'inscriptions (colonne 5 de nuit.tsv), cherche une preuve de restauration pour cet identifiant (meme environnement) et ajoute la ligne `restauration inscriptions : ...` avant le verdict. sans 4e argument : STOP (pas de preuve).
- verification : sur la base, `bash tests/test-inscriptions.sh` → 3 KO (le script repondait code 2 "usage", il refusait le 4e argument). sur c9be69f : `bash tests/test-controle.sh` → 3 OK, code 0 ; `bash tests/test-inscriptions.sh` → 3 OK, code 0.

J'ai utilisé l'ia pour générer ce tp.
Puis j'ai relu le code et pour chaque incompréhension je lui ai demandé de mettre ça de côté et de me faire un cours pour préparer mon partiel.
Compte tenu que nous avons 5 partiels cette semaine, j'ai utilisé le temps restant pour réviser.

### Q2 · Commits et pull request

- Romain Bouillard · ItsTrixi · SHA `99825b3` · ajoute `tests/test-inscriptions.sh` (3 cas : ok → GO code 0, absentes → STOP code 1, echec → STOP code 1, avec verification de la ligne de raison) et la ligne `bash tests/test-inscriptions.sh` dans le job `tests_controle` de `.gitlab-ci.yml`. un seul commit car les tests et leur lancement dans le pipeline vont ensemble. fait avant le controle pour voir les tests echouer sur la base.
- Noé Delquié · NoeDlq · SHA `13307da` · `scripts/verifier-sauvegardes.sh` : 4e argument facultatif, lecture du journal des restaurations, identifiant de la derniere sauvegarde, recherche de la preuve, ligne de restauration et verdict.
- Noé Delquié · NoeDlq · SHA `c9be69f` · `config/services-production.txt` : ajout de `inscriptions`, ce qui active le controle de restauration en production.
- pourquoi ce decoupage : `13307da` ne change rien pour l'inventaire actuel (tests historiques verts) ; `c9be69f` active le controle. chaque commit laisse le depot coherent et on peut annuler l'activation sans toucher au script.
- lien de notre pull request : https://github.com/Noedlq/TP-GIT/pull/1
- retour de revue (Romain sur le changement de Noé) : rejoue `bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production journaux/restaurations-absentes.tsv` → `STOP : 3/3 sauvegardes OK, restauration ABSENTE (production)`, code 1. correct : la preuve du journal porte sur `INS-20261208-001` (la veille), pas sur `INS-20261209-001`. remarque : sans 4e argument, le job `controle_sauvegardes` du pipeline donnera STOP ; il faudra lui passer le vrai journal des restaurations.

### Q3 · Décision de livraison

- version proposee : `c9be69f` (tete de `controle-inscriptions`), integree dans main par la pull request (fusion sans squash)
- SHA du code teste avant la redaction de cette reponse : `c9be69f`

| commande | verdict obtenu | code |
|---|---|---|
| `bash tests/test-controle.sh` | 3 OK (portail, connexion) | 0 |
| `bash tests/test-inscriptions.sh` | 3 OK | 0 |
| `bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production journaux/restaurations-ok.tsv` | `GO : 3/3 sauvegardes OK, restauration OK (production)` | 0 |
| `... journaux/restaurations-absentes.tsv` | `STOP : 3/3 sauvegardes OK, restauration ABSENTE (production)` | 1 |
| `... journaux/restaurations-echec.tsv` | `STOP : 3/3 sauvegardes OK, restauration ECHEC (production)` | 1 |

- decision : GO pour livrer cette version. les 3 journaux donnent le verdict attendu et les tests historiques passent toujours.
- preuve manquante : le pipeline gitlab n'a pas ete rejoue (depot sur github). le job `controle_sauvegardes` appelle encore le script avec 3 arguments, il affichera STOP tant qu'on ne lui passe pas le vrai journal des restaurations. verification suivante : lancer le pipeline avec ce journal et lire `rapport.txt`.
