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

## Partie 2 · Décision à 12 h 40

### Q4 · Hypothèse et reproduction

- premiere hypothese (avant de toucher au code) : le rapport de garde annonce "Restauration Inscriptions : OK — INS-20261209-001". on pense que ce OK vient d'un essai fait dans un autre environnement (recette) et pas en production : le controle qui a produit ce rapport aurait pris une preuve du bon identifiant sans regarder l'environnement.
- comment la verifier : comparer dans `restaurations-ticket.tsv` les lignes production et recette du meme identifiant, puis rejouer le ticket sur notre version du matin.
- resultat sur la version du matin (`50b4f41`) : `bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production journaux/restaurations-ticket.tsv` → `restauration inscriptions : ECHEC (03:00, INS-20261209-001)` puis `STOP : 3/3 sauvegardes OK, restauration ECHEC (production)`, code 1.
- lignes comparees pour `INS-20261209-001` : `03:00 production ... ECHEC` et `03:25 recette ... OK`. la ligne qui justifie la decision est celle de production a 03:00 (ECHEC) : c'est le seul essai en production et il a echoue. le OK de 03:25 est en recette, il ne prouve rien pour la production. hypothese confirmee : le GO du rapport de garde vient de la ligne de recette. notre version du matin filtrait deja par environnement.

### Q5 · Reprise du contrôle

- commit du matin repris : `50b4f41` (`livraison-matin`, fusion de la PR #1). branche creee avec `git switch -c incident origin/livraison-matin`.
- verdict fiable ? (Noé) : la selection etait deja correcte, une ligne de restauration ne compte que si `$2 == environnement && $3 == service_restaure`. on n'a pas change la regle, on a ajoute un test qui le demontre : `58e3a55` (fixture `restaurations-recette.tsv` : ECHEC en production a 03:06 puis OK en recette a 03:30 → STOP). verifie : si on retire le filtre sur l'environnement, ce test donne GO et echoue.
- rapport (Romain) : `c1ce9e1` ajoute `scripts/rapport.sh` avec `afficher_preuve VERDICT ENVIRONNEMENT IDENTIFIANT RAISON` et `tests/test-rapport.sh` (un exemple GO, un exemple STOP).
- commit de reprise du controle (Noé) : `ecfe47f`. le script charge `rapport.sh`, l'awk transmet les 4 valeurs convenues sur une ligne `@preuve`, le shell appelle la fonction. la raison cite aussi la preuve ignoree d'un autre environnement :

```
source "$(dirname "$0")/rapport.sh"
if ($2 != environnement && $3 == service_restaure) { ignoree[$4] = $2 " " $5 }
printf "@preuve\t%s\t%s\t%s\t%s\n", go ? "GO" : "STOP", environnement, id, raison
afficher_preuve "$verdict" "$env_preuve" "$id_preuve" "$raison"
```

- autres commits : `ff6a97e` (Noé) ajoute les journaux du ticket et du temoin ; `5d64fce` (Romain) ajoute `tests/test-incident.sh` et les nouveaux tests dans `.gitlab-ci.yml`.

### Q6 · Résultats et décision

- version reunie testee : `5d64fce` (branche `incident`)

| commande | verdict obtenu | code |
|---|---|---|
| `... production journaux/restaurations-ticket.tsv` | `STOP - preuve manquante : environnement production, identifiant INS-20261209-001 (restauration ECHEC a 03:00 ; ignoree : recette OK)` | 1 |
| `... production journaux/restaurations-temoin.tsv` | `GO - preuve retenue : environnement production, identifiant INS-20261209-001 (restauration OK a 03:00)` | 0 |
| `bash tests/test-controle.sh` | 3 OK | 0 |
| `bash tests/test-inscriptions.sh` | 4 OK | 0 |
| `bash tests/test-rapport.sh` | 2 OK | 0 |
| `bash tests/test-incident.sh` | 2 OK (ticket STOP, temoin GO) | 0 |

- decision transmise a l'equipe de garde : STOP. ne pas lancer la restauration d'inscriptions en production avec `INS-20261209-001` : le seul essai de restauration en production de cette sauvegarde a echoue (03:00). le OK de 03:25 a eu lieu en recette.
- prochaine action : analyser l'echec de 03:00, refaire un essai de restauration de `INS-20261209-001` en production, puis relancer le controle avec ce nouveau journal. GO seulement si une ligne `production ... OK` apparait pour cet identifiant.
- reste a verifier : le pipeline gitlab n'a pas ete rejoue (depot sur github).
