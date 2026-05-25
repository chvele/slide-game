#!/bin/bash

# настройки

WIDTH=31
HEIGHT=17

WALL="#"
EMPTY=" "
PLAYER="@"
EXIT="E"
TRAIL="."

# цвета

RED="\033[31m"
GREEN="\033[32m"
YELLOW="\033[33m"
CYAN="\033[36m"
RESET="\033[0m"

declare -a map

player_x=1
player_y=1

exit_x=0
exit_y=0

start_time=0

generate_map() {
    map=()

    for ((y=0; y<HEIGHT; y++)); do
        row=""

        for ((x=0;x<WIDTH;x++)); do
            # границы
            if (( x == 0 || y == 0 || x == WIDTH-1 || y = HEIGHT-1 )); then
                row+="$WALL"
            else
                rand=$((RANDOM % 100))

                if (( rand < 28 )); then
                    row+="$WALL"
                else
                    row+="$EMPTY"
                fi
            fi
        done

        map+=("$row")
    done

    carve_path
}

carve_path() {
    x=1
    y=1

    player_x=1
    player_y=1

    while (( x < WIDTH-2 || y < HEIGHT-2 )); do
        set_cell "$x" "$y" "$EMPTY"

        dir=$((RANDOM % 2))

        if (( dir == 0 && x < WIDTH-2 )); then
            ((x++))
        elif (( y < HEIGHT-2 )); then
            ((y++))
        fi
    done

    exit_x=$x
    exit_y=$y

    set_cell "$exit_x" "$exit_y" "$EXIT"
}

get_cell() {
    local x=$1
    local y=$2

    echo "${map[y]:x:1}"
}

set_cell() {
    local x=$1
    local y=$2
    local char=$3

    local row="${map[y]}"
    map[y]="${row:0:x}${char}${row:x+1}"
}

draw_map() {
    printf "\033c"

    current_time=$(date +%s)
    elapsed=$((current_time - start_time))

    echo -e "${CYAN}SLIDE GAME BASH${RESET}"
    echo -e "${YELLOW}Time:${RESET} ${elapsed}s"
    echo

    for ((y=0; y<HEIGHT; y++)); do
        line=""

        for ((x=0; x<WIDTH; x++)); do
            if (( x == player_x && y == player_y )); then
                line+="${GREEN}${PLAYER}${RESET}"
            else
                cell=$(get_cell "$x" "$y")

                case "$cell" in
                    "$WALL")
                        line+="${RED}${WALL}${RESET}"
                        ;;
                    "$EXIT")
                        line+="${YELLOW}${EXIT}${RESET}"
                        ;;
                    "$TRAIL")
                        line+="${CYAN}${TRAIL}${RESET}"
                        ;;
                    *)
                        line+=" "
                        ;;
                esac
            fi
        done

        echo -e "$line"
    done

    echo
    echo "Используйте стрелочки для передвижения"
    echo "Нажмите Q для выхода"
}

read_input() {
    direction=""

    read -rsn1 key

    if [[ $key == $'\x1b' ]]; then
        read -rsn2 key
    fi

    case "$key" in
        '[A')
            direction="UP"
            ;;
        '[B')
            direction="DOWN"
            ;;
        '[C')
            direction="RIGHT"
            ;;
        '[D')
            direction="LEFT"
            ;;
        q|Q)
            printf "\033c"
            exit
            ;;
    esac
}

clear_trail() {
    for ((y=0;y<HEIGHT;y++)); do
        for ((x=0;x<WIDTH;x++)); do
            cell=$(get_cell "$x" "$y")

            if [[ "$cell" == "$TRAIL" ]]; then
                set_cell "$x" "$y" "$EMPTY"
            fi
        done
    done
}

move_player() {
    clear_trail

    dx=0
    dy=0

    case "$direction" in
        "UP")
            dy=-1
            ;;
        "DOWN")
            dy=1
            ;;
        "LEFT")
            dx=-1
            ;;
        "RIGHT")
            dx=1
            ;;
    esac

    while true
    do
        next_x=$((player_x + dx))
        next_y=$((player_y + dy))

        next_cell=$(get_cell "$next_x" "$next_y")

        if [[ "$next_cell" == "$WALL" ]]; then
            break
        fi

        set_cell "$player_x" "$player_y" "$TRAIL"

        player_x=$next_x
        player_y=$next_y

        draw_map
        sleep 0.03

        if [[ "$next_cell" == "$EXIT" ]]; then
            win_screen
        fi
    done
}

win_screen() {
    current_time=$(date +%s)
    elapsed=$((current_time - start_time))

    printf "\033c"

    echo
    echo -e "${GREEN}LEVEL COMPLETE!${RESET}"
    echo
    echo -e "${YELLOW}Ваше время:${RESET} ${elapsed} секунд"
    echo
    echo "Нажмите любую клавишу, чтобы перейти на следующий уровень"

    read -rsn1

    generate_map

    start_time=$(date +%s)
}

init_game() {

    generate_map

    start_time=$(date +%s)
}

init_game
while true
do
    draw_map
    read_input
    move_player
done
