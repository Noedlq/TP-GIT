#!/usr/bin/env bash
set -u

# Rejoue la commande convenue avec chacun des trois journaux des restaurations.
controle=scripts/verifier-sauvegardes.sh
inventaire=config/services-production.txt
journal=journaux/nuit.tsv
echecs=0

verifier() {
    local cas=$1 restaurations=$2 code_attendu=$3 verdict_attendu=$4 motif_attendu=$5
    local resultat code=0
    resultat=$(bash "$controle" "$inventaire" "$journal" production "$restaurations" 2>&1) || code=$?
    if [[ "$code" -eq "$code_attendu" ]] \
        && printf '%s\n' "$resultat" | grep -Fxq "$verdict_attendu" \
        && printf '%s\n' "$resultat" | grep -Fxq "$motif_attendu"; then
        printf 'OK : %s\n' "$cas"
    else
        printf 'KO : %s (code %s, attendu %s)\n%s\n' "$cas" "$code" "$code_attendu" "$resultat"
        echecs=$((echecs + 1))
    fi
}

verifier 'preuve reussie pour le bon identifiant -> GO' \
    journaux/restaurations-ok.tsv 0 \
    'GO : 3/3 sauvegardes OK, restauration OK (production)' \
    'restauration inscriptions : OK (03:06, INS-20261209-001)'

verifier 'aucune preuve pour cet identifiant -> STOP' \
    journaux/restaurations-absentes.tsv 1 \
    'STOP : 3/3 sauvegardes OK, restauration ABSENTE (production)' \
    'restauration inscriptions : ABSENTE (aucune preuve pour INS-20261209-001)'

verifier 'essai de restauration echoue -> STOP' \
    journaux/restaurations-echec.tsv 1 \
    'STOP : 3/3 sauvegardes OK, restauration ECHEC (production)' \
    'restauration inscriptions : ECHEC (03:06, INS-20261209-001)'

verifier 'preuve OK en recette seulement -> STOP en production' \
    tests/fixtures/restaurations-recette.tsv 1 \
    'STOP : 3/3 sauvegardes OK, restauration ECHEC (production)' \
    'restauration inscriptions : ECHEC (03:06, INS-20261209-001)'

exit $((echecs == 0 ? 0 : 1))
