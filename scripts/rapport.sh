#!/usr/bin/env bash
# Affiche la preuve qui justifie la decision.
# Usage : afficher_preuve VERDICT ENVIRONNEMENT IDENTIFIANT RAISON

afficher_preuve() {
    local verdict=$1 environnement=$2 identifiant=$3 raison=$4
    if [[ "$verdict" == GO ]]; then
        printf 'GO - preuve retenue : environnement %s, identifiant %s (%s)\n' \
            "$environnement" "$identifiant" "$raison"
    else
        printf 'STOP - preuve manquante : environnement %s, identifiant %s (%s)\n' \
            "$environnement" "$identifiant" "$raison"
    fi
}
