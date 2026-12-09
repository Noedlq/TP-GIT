#!/usr/bin/env bash
set -u

# Verifie la sortie sur le journal du ticket (STOP) et sur le temoin sain (GO).
controle=scripts/verifier-sauvegardes.sh
ticket=journaux/restaurations-ticket.tsv
temoin=journaux/restaurations-temoin.tsv
echecs=0

verifier() {
    local cas=$1 restaurations=$2 code_attendu=$3 motif_attendu=$4
    local resultat code=0
    resultat=$(bash "$controle" config/services-production.txt journaux/nuit.tsv production "$restaurations" 2>&1) || code=$?
    if [[ "$code" -eq "$code_attendu" ]] && printf '%s\n' "$resultat" | grep -Eq "$motif_attendu"; then
        printf 'OK : %s\n' "$cas"
    else
        printf 'KO : %s (code %s, attendu %s)\n%s\n' "$cas" "$code" "$code_attendu" "$resultat"
        echecs=$((echecs + 1))
    fi
}

verifier 'ticket -> STOP, preuve de production manquante' "$ticket" 1 \
    '^STOP - preuve manquante : environnement production, identifiant INS-'
verifier 'temoin sain -> GO, preuve de production retenue' "$temoin" 0 \
    '^GO - preuve retenue : environnement production, identifiant INS-'

exit $((echecs == 0 ? 0 : 1))
