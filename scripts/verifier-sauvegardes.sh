#!/usr/bin/env bash
set -u

if [[ $# -lt 3 || $# -gt 4 ]]; then
    printf 'Usage : bash %s INVENTAIRE JOURNAL ENVIRONNEMENT [RESTAURATIONS]\n' "$0" >&2
    exit 2
fi

inventaire=$1
journal=$2
environnement=$3
if [[ ! -r "$inventaire" || ! -r "$journal" ]]; then
    printf 'Inventaire ou journal illisible.\n' >&2
    exit 2
fi

source "$(dirname "$0")/rapport.sh"

fichiers=("$inventaire" "$journal")
if [[ $# -eq 4 ]]; then
    if [[ ! -r "$4" ]]; then
        printf 'Journal des restaurations illisible.\n' >&2
        exit 2
    fi
    fichiers+=("$4")
fi

sortie=$(awk -F '\t' -v environnement="$environnement" -v service_restaure=inscriptions '
    FILENAME == ARGV[1] {
        if ($0 != "" && !($0 in attendu)) {
            attendu[$0] = 1
            ordre[++nombre] = $0
        }
        next
    }

    ARGC > 3 && FILENAME == ARGV[3] {
        if ($2 != environnement && $3 == service_restaure) {
            ignoree[$4] = $2 " " $5
        }
        if ($2 == environnement && $3 == service_restaure) {
            if (!($4 in heure_restauration) || $1 >= heure_restauration[$4]) {
                heure_restauration[$4] = $1
                statut_restauration[$4] = $5
            }
        }
        next
    }

    $3 in attendu && $2 == environnement {
        if (!($3 in heure) || $1 >= heure[$3]) {
            heure[$3] = $1
            statut[$3] = $4
            identifiant[$3] = $5
        }
    }

    END {
        if (nombre == 0) {
            print "Inventaire vide." > "/dev/stderr"
            exit 2
        }
        for (i = 1; i <= nombre; i++) {
            service = ordre[i]
            if (service in statut) {
                printf "%s : %s (%s)\n", service, statut[service], heure[service]
                if (statut[service] == "OK") {
                    succes++
                }
            } else {
                printf "%s : ABSENT\n", service
            }
        }

        restauration_ok = 1
        suffixe = ""
        if (service_restaure in attendu) {
            id = identifiant[service_restaure]
            if (!(service_restaure in statut)) {
                etat = "ABSENTE"
                detail = "aucune sauvegarde dans le journal"
                id = "-"
                raison = "aucune sauvegarde de " service_restaure
            } else if (ARGC <= 3) {
                etat = "ABSENTE"
                detail = "journal des restaurations non fourni"
                raison = detail
            } else if (!(id in statut_restauration)) {
                etat = "ABSENTE"
                detail = "aucune preuve pour " id
                raison = "aucun essai de restauration en " environnement
            } else {
                etat = statut_restauration[id]
                detail = heure_restauration[id] ", " id
                raison = "restauration " etat " a " heure_restauration[id]
            }
            if (etat != "OK" && id in ignoree) {
                raison = raison " ; ignoree : " ignoree[id]
            }
            printf "restauration %s : %s (%s)\n", service_restaure, etat, detail
            restauration_ok = (etat == "OK")
            suffixe = ", restauration " etat
        }

        go = (succes == nombre && restauration_ok)
        printf "%s : %d/%d sauvegardes OK%s (%s)\n",
            go ? "GO" : "STOP", succes, nombre, suffixe, environnement
        if (service_restaure in attendu) {
            if (restauration_ok && succes != nombre) {
                raison = "sauvegardes incompletes : " succes "/" nombre " OK"
            }
            printf "@preuve\t%s\t%s\t%s\t%s\n",
                go ? "GO" : "STOP", environnement, id, raison
        }
        exit (go ? 0 : 1)
    }
' "${fichiers[@]}")
code=$?

while IFS= read -r ligne; do
    if [[ "$ligne" == @preuve$'\t'* ]]; then
        IFS=$'\t' read -r _ verdict env_preuve id_preuve raison <<< "$ligne"
        afficher_preuve "$verdict" "$env_preuve" "$id_preuve" "$raison"
    elif [[ -n "$ligne" ]]; then
        printf '%s\n' "$ligne"
    fi
done <<< "$sortie"
exit "$code"
