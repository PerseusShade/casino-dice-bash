ROUGE='\033[0;31m'
VERT='\033[0;32m'
JAUNE='\033[1;33m'
BLEU='\033[0;34m'
CYAN='\033[0;36m'
GRAS='\033[1m'
NC='\033[0m'

MAX_JOUEURS=6
BONUS_TRIS=50
BONUS_ECHELLE=30
BONUS_PAIRE=10

attendre_entree() {
    local message="$1"
    while read -r -t 0.01; do :; done
    read -p "$message" vide
}

afficher_en_tete() {
    clear
    echo -e "${CYAN}${GRAS}====================================================${NC}"
    echo -e "${JAUNE}${GRAS}               JEU DE DÉS CASINO                ${NC}"
    echo -e "${CYAN}${GRAS}====================================================${NC}"
    echo ""
}

afficher_regles() {
    afficher_en_tete
    echo -e "${GRAS}--- RÈGLES DU JEU ---${NC}"
    echo "Le but du jeu est d'obtenir 3 combinaisons précises en lançant 3 dés :"
    echo "  - Tris    : Les 3 dés ont la même valeur (ex: 4-4-4)."
    echo "  - Paire   : Au moins 2 dés ont la même valeur (ex: 2-2-5)."
    echo "  - Échelle : Les 3 dés se suivent (ex: 1-2-3 ou 4-6-5)."
    echo ""
    echo "À chaque tour, une seule combinaison maximum peut être validée."
    echo ""
    echo -e "${GRAS}Mode 1 (Classique) :${NC}"
    echo "Le jeu continue jusqu'à ce qu'un joueur valide les 3 combinaisons."
    echo ""
    echo -e "${GRAS}Mode 2 (Limite de tours & Points) :${NC}"
    echo "La partie s'arrête après un nombre défini de tours (max 100)."
    echo "Chaque joueur gagne la somme de ses dés à chaque tour."
    echo "Des points bonus sont accordés selon la rareté des combinaisons :"
    echo "  + $BONUS_TRIS pts pour un Tris"
    echo "  + $BONUS_ECHELLE pts pour une Échelle"
    echo "  + $BONUS_PAIRE pts pour une Paire"
    echo "Le nombre de fois où chaque combinaison est obtenue est comptabilisé."
    echo "Le joueur avec le plus de points à la fin l'emporte."
    echo ""
    attendre_entree "Appuyez sur [ENTRÉE] pour revenir au menu..."
}

afficher_tableau_scores() {
    echo -e "${GRAS}--- TABLEAU DES SCORES ---${NC}"
    echo "------------------------------------------------------------"

    if [[ "$mode_jeu" == "2" ]]; then
        echo -e "Nom          | Score  | Tris       | Paire      | Échelle"
    else
        echo -e "Nom          | Tris       | Paire      | Échelle"
    fi
    echo "------------------------------------------------------------"

    for (( i=1; i<=nb_joueurs; i++ )); do
        t_val=${tris_obtenu[$i]}
        p_val=${paire_obtenue[$i]}
        e_val=${echelle_obtenue[$i]}

        t_col=$NC; p_col=$NC; e_col=$NC

        if [[ $t_val -gt 0 ]]; then t_col=$VERT; fi
        if [[ $p_val -gt 0 ]]; then p_col=$VERT; fi
        if [[ $e_val -gt 0 ]]; then e_col=$VERT; fi

        if [[ "$mode_jeu" == "2" ]]; then
            t_str=$(printf " %-2s" "$t_val")
            p_str=$(printf " %-2s" "$p_val")
            e_str=$(printf " %-2s" "$e_val")
        else
            t_str="[ ]"; p_str="[ ]"; e_str="[ ]"
            if [[ $t_val -gt 0 ]]; then t_str="[X]"; fi
            if [[ $p_val -gt 0 ]]; then p_str="[X]"; fi
            if [[ $e_val -gt 0 ]]; then e_str="[X]"; fi
        fi

        nom_affiche=$(printf "%-12s" "${noms_joueurs[$i]}")

        if [[ "$mode_jeu" == "2" ]]; then
            score_affiche=$(printf "%-6s" "${score_points[$i]}")
            echo -e "$nom_affiche | $score_affiche | ${t_col}${t_str}${NC}        | ${p_col}${p_str}${NC}        | ${e_col}${e_str}${NC}"
        else
            echo -e "$nom_affiche | ${t_col}${t_str}${NC}        | ${p_col}${p_str}${NC}        | ${e_col}${e_str}${NC}"
        fi
    done
    echo "------------------------------------------------------------"
    echo ""
}

while true; do
    afficher_en_tete
    echo -e "${GRAS}MENU PRINCIPAL${NC}"
    echo "1. Démarrer une partie - Mode Classique"
    echo "2. Démarrer une partie - Mode Limite de tours (Points)"
    echo "3. Afficher les règles"
    echo "4. Quitter"
    echo ""
    read -p "Votre choix (1-4) : " choix_menu

    if [[ "$choix_menu" == "4" ]]; then
        echo ""
        echo "Au revoir !"
        exit 0
    elif [[ "$choix_menu" == "3" ]]; then
        afficher_regles
        continue
    elif [[ "$choix_menu" != "1" && "$choix_menu" != "2" ]]; then
        continue
    fi

    mode_jeu=$choix_menu

    afficher_en_tete
    echo -e "${GRAS}Configuration de la partie${NC}"

    nb_joueurs=0
    while [[ $nb_joueurs -lt 1 || $nb_joueurs -gt $MAX_JOUEURS ]]; do
        read -p "Combien de joueurs vont participer ? (Max $MAX_JOUEURS) : " nb_joueurs
        if ! [[ "$nb_joueurs" =~ ^[0-9]+$ ]] || [[ $nb_joueurs -lt 1 || $nb_joueurs -gt $MAX_JOUEURS ]]; then
            echo -e "${ROUGE}Veuillez entrer un nombre valide entre 1 et $MAX_JOUEURS.${NC}"
            nb_joueurs=0
        fi
    done

    declare -a noms_joueurs
    for (( i=1; i<=nb_joueurs; i++ )); do
        read -p "Nom du joueur $i (10 lettres max) : " nom_saisi
        nom_saisi=${nom_saisi:0:10}
        if [[ -z "$nom_saisi" ]]; then nom_saisi="Joueur $i"; fi
        noms_joueurs[$i]=$nom_saisi
    done

    max_tours=0
    if [[ "$mode_jeu" == "2" ]]; then
        echo ""
        while [[ $max_tours -lt 1 || $max_tours -gt 100 ]]; do
            read -p "Combien de tours maximum pour cette partie ? (1-100) : " max_tours
            if ! [[ "$max_tours" =~ ^[0-9]+$ ]] || [[ $max_tours -lt 1 || $max_tours -gt 100 ]]; then
                echo -e "${ROUGE}Nombre de tours invalide.${NC}"
                max_tours=0
            fi
        done
    fi

    tris_obtenu=()
    paire_obtenue=()
    echelle_obtenue=()
    score_points=()
    final_d1=()
    final_d2=()
    final_d3=()
    liste_gagnants=()

    for (( i=1; i<=nb_joueurs; i++ )); do
        tris_obtenu[$i]=0
        paire_obtenue[$i]=0
        echelle_obtenue[$i]=0
        score_points[$i]=0
    done

    round_actuel=0
    jeu_en_cours=true
    fin_par_limite=false

    while [[ "$jeu_en_cours" == true ]]; do
        ((round_actuel++))

        afficher_en_tete
        if [[ "$mode_jeu" == "2" ]]; then
            echo -e "Mode Points : Tour ${BLEU}$round_actuel / $max_tours${NC}"
        fi

        afficher_tableau_scores

        echo -e "${BLEU}${GRAS}>>> ROUND $round_actuel <<<${NC}"
        attendre_entree "Appuyez sur [ENTRÉE] pour lancer les dés..."
        echo -en "\033[1A\033[K"

        echo -e "${JAUNE}${GRAS}RÉSULTATS DU ROUND $round_actuel :${NC}"
        for (( j=1; j<=nb_joueurs; j++ )); do echo ""; done

        for (( joueur=1; joueur<=nb_joueurs; joueur++ )); do
            final_d1[$joueur]=$((1 + RANDOM % 6))
            final_d2[$joueur]=$((1 + RANDOM % 6))
            final_d3[$joueur]=$((1 + RANDOM % 6))
        done

        for a in {1..12}; do
            echo -en "\033[${nb_joueurs}A"
            for (( j=1; j<=nb_joueurs; j++ )); do
                nom_anim=$(printf "%-12s" "${noms_joueurs[$j]}")
                if [[ $a -eq 12 ]]; then
                    echo -e "$nom_anim : [ ${final_d1[$j]} ] - [ ${final_d2[$j]} ] - [ ${final_d3[$j]} ]\033[K"
                else
                    echo -e "$nom_anim : [ $((1+RANDOM%6)) ] - [ $((1+RANDOM%6)) ] - [ $((1+RANDOM%6)) ]\033[K"
                fi
            done
            sleep 0.08
        done

        nouveautes_tour=""

        for (( joueur=1; joueur<=nb_joueurs; joueur++ )); do
            d1=${final_d1[$joueur]}
            d2=${final_d2[$joueur]}
            d3=${final_d3[$joueur]}
            nom_j=${noms_joueurs[$joueur]}

            if [[ "$mode_jeu" == "2" ]]; then
                somme_des=$((d1 + d2 + d3))
                score_points[$joueur]=$((score_points[$joueur] + somme_des))
            fi

            combinaison_cochee=false

            if [[ "$combinaison_cochee" == false ]]; then
                if [[ "$mode_jeu" == "2" || ${tris_obtenu[$joueur]} -eq 0 ]]; then
                    if [[ $d1 -eq $d2 && $d2 -eq $d3 ]]; then
                        ((tris_obtenu[$joueur]++))
                        combinaison_cochee=true
                        if [[ "$mode_jeu" == "2" ]]; then
                            score_points[$joueur]=$((score_points[$joueur] + BONUS_TRIS))
                            nouveautes_tour+="-> $nom_j a obtenu un ${VERT}Tris${NC} (+${BONUS_TRIS} pts) !\n"
                        else
                            nouveautes_tour+="-> $nom_j a obtenu un ${VERT}Tris${NC} !\n"
                        fi
                    fi
                fi
            fi

            if [[ "$combinaison_cochee" == false ]]; then
                if [[ "$mode_jeu" == "2" || ${paire_obtenue[$joueur]} -eq 0 ]]; then
                    if [[ $d1 -eq $d2 || $d2 -eq $d3 || $d1 -eq $d3 ]]; then
                        ((paire_obtenue[$joueur]++))
                        combinaison_cochee=true
                        if [[ "$mode_jeu" == "2" ]]; then
                            score_points[$joueur]=$((score_points[$joueur] + BONUS_PAIRE))
                            nouveautes_tour+="-> $nom_j a obtenu une ${VERT}Paire${NC} (+${BONUS_PAIRE} pts) !\n"
                        else
                            nouveautes_tour+="-> $nom_j a obtenu une ${VERT}Paire${NC} !\n"
                        fi
                    fi
                fi
            fi

            if [[ "$combinaison_cochee" == false ]]; then
                if [[ "$mode_jeu" == "2" || ${echelle_obtenue[$joueur]} -eq 0 ]]; then
                    v1=$d1; v2=$d2; v3=$d3
                    if [[ $v1 -gt $v2 ]]; then tmp=$v1; v1=$v2; v2=$tmp; fi
                    if [[ $v2 -gt $v3 ]]; then tmp=$v2; v2=$v3; v3=$tmp; fi
                    if [[ $v1 -gt $v2 ]]; then tmp=$v1; v1=$v2; v2=$tmp; fi

                    if [[ $((v1 + 1)) -eq $v2 && $((v2 + 1)) -eq $v3 ]]; then
                        ((echelle_obtenue[$joueur]++))
                        combinaison_cochee=true
                        if [[ "$mode_jeu" == "2" ]]; then
                            score_points[$joueur]=$((score_points[$joueur] + BONUS_ECHELLE))
                            nouveautes_tour+="-> $nom_j a obtenu une ${VERT}Échelle${NC} (+${BONUS_ECHELLE} pts) !\n"
                        else
                            nouveautes_tour+="-> $nom_j a obtenu une ${VERT}Échelle${NC} !\n"
                        fi
                    fi
                fi
            fi

            if [[ "$mode_jeu" == "1" ]]; then
                if [[ ${tris_obtenu[$joueur]} -ge 1 && ${paire_obtenue[$joueur]} -ge 1 && ${echelle_obtenue[$joueur]} -ge 1 ]]; then
                    jeu_en_cours=false
                fi
            fi
        done

        if [[ "$jeu_en_cours" == true && "$mode_jeu" == "2" && $round_actuel -ge $max_tours ]]; then
            jeu_en_cours=false
            fin_par_limite=true
        fi

        echo ""
        if [[ -n "$nouveautes_tour" ]]; then
            echo -e "${GRAS}Nouvelles validations :${NC}"
            echo -e "$nouveautes_tour"
        else
            echo -e "${ROUGE}Aucune nouvelle combinaison validée à ce round.${NC}"
            echo ""
        fi

        if [[ "$jeu_en_cours" == true ]]; then
            attendre_entree "Appuyez sur [ENTRÉE] pour passer au round suivant..."
        fi
    done

    if [[ "$mode_jeu" == "1" ]]; then
        for (( j=1; j<=nb_joueurs; j++ )); do
            if [[ ${tris_obtenu[$j]} -ge 1 && ${paire_obtenue[$j]} -ge 1 && ${echelle_obtenue[$j]} -ge 1 ]]; then
                liste_gagnants+=("${noms_joueurs[$j]}")
            fi
        done
    else
        max_score=-1
        for (( j=1; j<=nb_joueurs; j++ )); do
            if [[ ${score_points[$j]} -gt $max_score ]]; then
                max_score=${score_points[$j]}
            fi
        done
        for (( j=1; j<=nb_joueurs; j++ )); do
            if [[ ${score_points[$j]} -eq $max_score ]]; then
                liste_gagnants+=("${noms_joueurs[$j]}")
            fi
        done
    fi

    afficher_en_tete
    afficher_tableau_scores

    echo -e "${JAUNE}${GRAS}****************************************************${NC}"
    echo -e "${JAUNE}${GRAS}* FIN DE LA PARTIE                                 *${NC}"
    echo -e "${JAUNE}${GRAS}****************************************************${NC}"
    echo ""

    if [[ "$fin_par_limite" == true ]]; then
        echo -e "${BLEU}La limite de $max_tours tours a été atteinte !${NC}"
    fi

    nb_gagnants=${#liste_gagnants[@]}

    if [[ $nb_gagnants -gt 1 ]]; then
        noms_format=$(IFS=", " ; echo "${liste_gagnants[*]}")
        echo -e "${VERT}${GRAS}Incroyable ! Égalité entre : $noms_format !${NC}"
    else
        echo -e "${VERT}${GRAS}Félicitations ! ${liste_gagnants[0]} remporte la victoire !${NC}"
    fi

    if [[ "$mode_jeu" == "2" ]]; then
        echo -e "Score final du vainqueur : ${BLEU}${GRAS}$max_score points${NC}"
    fi

    echo -e "La partie s'est terminée en ${BLEU}$round_actuel rounds${NC}."
    echo ""
    attendre_entree "Appuyez sur [ENTRÉE] pour retourner au menu principal..."
done