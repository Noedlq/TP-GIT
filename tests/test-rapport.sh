#!/usr/bin/env bash
set -eu

# Teste la fonction d'affichage seule, avec un exemple GO et un exemple STOP.
source scripts/rapport.sh

resultat=$(afficher_preuve GO production INS-20261209-001 'restauration OK a 03:06')
[[ "$resultat" == 'GO - preuve retenue : environnement production, identifiant INS-20261209-001 (restauration OK a 03:06)' ]]
printf 'OK : exemple GO affiche la preuve retenue.\n'

resultat=$(afficher_preuve STOP production INS-20261209-001 'aucun essai reussi en production')
[[ "$resultat" == 'STOP - preuve manquante : environnement production, identifiant INS-20261209-001 (aucun essai reussi en production)' ]]
printf 'OK : exemple STOP affiche la preuve manquante.\n'
