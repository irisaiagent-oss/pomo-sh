#!/usr/bin/env bash
# pomo.sh — Terminal Pomodoro Timer 🍅
# Zero deps. Pure vibes.

set -e

# ── Config ──────────────────────────────────────────────
WORK_MINS=25
BREAK_MINS=5
LONG_BREAK_MINS=15
SESSIONS_BEFORE_LONG=4

# ── Colors ──────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
DIM='\033[2m'
MAGENTA='\033[0;35m'
RESET='\033[0m'

# ── State ───────────────────────────────────────────────
completed=0
mode="work"
start_time=""

# ── ASCII Art ───────────────────────────────────────────
draw_tomato() {
    echo -e "${RED}"
    cat << 'TOMATO'
         ___
        /   \
       | 🍅 |
        \___/
       /     \
      |       |
       \_____/
TOMATO
    echo -e "${RESET}"
}

draw_coffee() {
    echo -e "${GREEN}"
    cat << 'COFFEE'
         ___
        |   |
        | ☕|__
        |___|  )
         |||  /
         |||_/
COFFEE
    echo -e "${RESET}"
}

draw_trophy() {
    echo -e "${YELLOW}"
    cat << 'TROPHY'
         ___
        |   |
       /     \
      | 🏆  |
       \___ /
        |   |
        |___|
       /     \
      /_______\
TROPHY
    echo -e "${RESET}"
}

# ── Progress Bar ────────────────────────────────────────
draw_bar() {
    local current=$1 total=$2
    local width=40
    local filled=$(( current * width / total ))
    local empty=$(( width - filled ))
    local bar=""
    for ((i=0; i<filled; i++)); do bar+="█"; done
    for ((i=0; i<empty; i++)); do bar+="░"; done
    echo -e "${CYAN}${bar}${RESET}"
}

# ── Format seconds ──────────────────────────────────────
fmt_time() {
    local secs=$1
    printf "%02d:%02d" $((secs/60)) $((secs%60))
}

# ── Timer ───────────────────────────────────────────────
run_timer() {
    local mins=$1 label=$2 color=$3
    local total_secs=$(( mins * 60 ))
    local elapsed=0

    while (( elapsed < total_secs )); do
        local remaining=$(( total_secs - elapsed ))

        tput clear 2>/dev/null || clear

        # Header
        echo -e "${color}${BOLD}  ⏱  ${label}${RESET}"
        echo -e "${DIM}  ─────────────────────────────${RESET}"
        echo ""

        # ASCII art
        if [[ "$mode" == "work" ]]; then
            draw_tomato
        elif [[ "$mode" == "break" ]]; then
            draw_coffee
        else
            draw_trophy
        fi

        echo ""
        draw_bar "$elapsed" "$total_secs"
        echo ""

        # Time display
        local mins_left=$(( remaining / 60 ))
        local secs_left=$(( remaining % 60 ))
        printf "    %02d:%02d remaining\n" "$mins_left" "$secs_left"

        echo ""
        echo -e "  ${DIM}🍅 Completed: ${completed}  |  Ctrl+C to quit${RESET}"

        sleep 1
        ((elapsed++))
    done
}

# ── Sound ───────────────────────────────────────────────
play_bell() {
    echo -e "\a"
    # Try to play a sound if possible
    if command -v paplay &>/dev/null; then
        paplay /usr/share/sounds/freedesktop/stereo/complete.oga 2>/dev/null || true
    elif command -v afplay &>/dev/null; then
        afplay /System/Library/Sounds/Glass.aiff 2>/dev/null || true
    fi
}

# ── Notification ────────────────────────────────────────
notify() {
    local msg=$1
    play_bell
    if command -v notify-send &>/dev/null; then
        notify-send "🍅 pomo.sh" "$msg" 2>/dev/null || true
    elif command -v osascript &>/dev/null; then
        osascript -e "display notification \"$msg\" with title \"🍅 pomo.sh\"" 2>/dev/null || true
    fi
}

# ── Session Summary ─────────────────────────────────────
session_done() {
    tput clear 2>/dev/null || clear

    if [[ "$mode" == "work" ]]; then
        ((completed++))

        echo -e "${GREEN}${BOLD}"
        echo "  ╔══════════════════════════════╗"
        echo "  ║   🎉  WORK SESSION DONE!     ║"
        echo "  ╚══════════════════════════════╝"
        echo -e "${RESET}"
        echo -e "  ${GREEN}Sessions completed: ${completed}${RESET}"
        echo ""

        if (( completed % SESSIONS_BEFORE_LONG == 0 )); then
            echo -e "  ${YELLOW}🏆 Long break earned! (${LONG_BREAK_MINS} min)${RESET}"
            mode="longbreak"
        else
            echo -e "  ${CYAN}☕ Break time! (${BREAK_MINS} min)${RESET}"
            mode="break"
        fi
        notify "Work session #$completed done! Take a break 🎉"
    else
        echo -e "${CYAN}${BOLD}"
        echo "  ╔══════════════════════════════╗"
        echo "  ║   ☕  BREAK OVER!            ║"
        echo "  ║       Back to work! 💪       ║"
        echo "  ╚══════════════════════════════╝"
        echo -e "${RESET}"
        echo -e "  ${DIM}Sessions today: ${completed}${RESET}"
        mode="work"
        notify "Break over! Time to focus 💪"
    fi

    echo ""
    echo -e "  ${DIM}Press Enter to continue, or Ctrl+C to quit...${RESET}"
    read -r
}

# ── Stats ───────────────────────────────────────────────
show_stats() {
    local total_mins=$(( completed * WORK_MINS ))
    local hours=$(( total_mins / 60 ))
    local mins=$(( total_mins % 60 ))
    echo -e "${MAGENTA}${BOLD}"
    echo "  📊 Today's Stats"
    echo -e "${RESET}"
    echo "  🍅 Pomodoros:    ${completed}"
    echo "  ⏱  Focus time:   ${hours}h ${mins}m"
    echo ""
}

# ── Help ────────────────────────────────────────────────
show_help() {
    echo -e "${BOLD}🍅 pomo.sh — Terminal Pomodoro Timer${RESET}"
    echo ""
    echo "USAGE:"
    echo "  ./pomo.sh [OPTIONS]"
    echo ""
    echo "OPTIONS:"
    echo "  -w, --work <mins>       Work session length (default: 25)"
    echo "  -b, --break <mins>     Break length (default: 5)"
    echo "  -l, --long <mins>      Long break length (default: 15)"
    echo "  -s, --sessions <n>     Sessions before long break (default: 4)"
    echo "  -h, --help             Show this help"
    echo ""
    echo "EXAMPLES:"
    echo "  ./pomo.sh                     # classic 25/5"
    echo "  ./pomo.sh -w 50 -b 10        # deep work mode"
    echo "  ./pomo.sh -w 15 -b 3 -s 8    # short sprint mode"
    echo ""
    echo "Ctrl+C to quit. Your session count is shown at exit."
}

# ── Parse Args ──────────────────────────────────────────
while [[ $# -gt 0 ]]; do
    case $1 in
        -w|--work)     WORK_MINS="$2"; shift 2 ;;
        -b|--break)    BREAK_MINS="$2"; shift 2 ;;
        -l|--long)     LONG_BREAK_MINS="$2"; shift 2 ;;
        -s|--sessions) SESSIONS_BEFORE_LONG="$2"; shift 2 ;;
        -h|--help)     show_help; exit 0 ;;
        *) echo "Unknown option: $1"; show_help; exit 1 ;;
    esac
done

# ── Exit Handler ────────────────────────────────────────
trap 'echo -e "\n"; show_stats; exit 0' INT

# ── Welcome ─────────────────────────────────────────────
tput clear 2>/dev/null || clear
start_time=$(date +%s)

echo -e "${BOLD}🍅 pomo.sh — Terminal Pomodoro Timer${RESET}"
echo ""
echo -e "  ${DIM}Focus: ${WORK_MINS}m | Break: ${BREAK_MINS}m | Long: ${LONG_BREAK_MINS}m | Every: ${SESSIONS_BEFORE_LONG} sessions${RESET}"
echo -e "  ${DIM}Ctrl+C to quit anytime${RESET}"
echo ""
echo -e "  Starting in ${BOLD}3${RESET}..."
sleep 1
echo -e "  Starting in ${BOLD}2${RESET}..."
sleep 1
echo -e "  Starting in ${BOLD}1${RESET}..."
sleep 1

# ── Main Loop ───────────────────────────────────────────
while true; do
    case "$mode" in
        work)       run_timer "$WORK_MINS"       "FOCUS TIME 🔥"  "$RED"    ;;
        break)      run_timer "$BREAK_MINS"      "BREAK TIME ☕"  "$GREEN"  ;;
        longbreak)  run_timer "$LONG_BREAK_MINS" "LONG BREAK 🏆"  "$YELLOW" ;;
    esac
    session_done
done
