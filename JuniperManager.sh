#!/usr/bin/env bash

#MIT License

#Copyright (c) 2026 Ron Senykoff

#Permission is hereby granted, free of charge, to any person obtaining a copy
#of this software and associated documentation files (the "Software"), to deal
#in the Software without restriction, including without limitation the rights
#to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
#copies of the Software, and to permit persons to whom the Software is
#furnished to do so, subject to the following conditions:

#The above copyright notice and this permission notice shall be included in all
#copies or substantial portions of the Software.

#THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
#IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
#FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
#AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
#LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
#OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
#SOFTWARE.

# Interactive Juniper EX3300 Port & Health Manager (Arrow-Key UI + 11 Themes + Animated Banner)
set -u

SWITCH_USER=""
SWITCH_IP=""
SAVED_USER=""
SAVED_IP=""
CTRL_SOCKET="/tmp/juniper_ssh_ctrl_$$"
CONFIG_FILE="${HOME:-/tmp}/.juniperManager"
THEME_FILE="${HOME:-/tmp}/.juniper-ports.theme"
DEFAULT_THEME="juniper"
SKIP_ANIM=0

# Load saved theme or honor NO_COLOR
if [[ -n "${NO_COLOR:-}" ]]; then
  CURRENT_THEME="mono"
elif [[ -f "$THEME_FILE" ]]; then
  CURRENT_THEME=$(<"$THEME_FILE")
else
  CURRENT_THEME="$DEFAULT_THEME"
fi

# Parse optional CLI arguments (--theme <name>, --no-anim)
while [[ $# -gt 0 ]]; do
  case "$1" in
    -t|--theme)
      if [[ -n "${2:-}" ]]; then
        CURRENT_THEME="${2,,}"
        shift 2
      else
        echo "Error: --theme requires a theme name (juniper, cyberpunk, matrix, amber, nord, dracula, synthwave, crimson, ocean, solarized, mono)."
        exit 1
      fi
      ;;
    --no-anim)
      SKIP_ANIM=1
      shift
      ;;
    *)
      shift
      ;;
  esac
done

# Apply ANSI color palette for the active theme
apply_theme() {
  local theme="${1,,}"
  C_RESET=$'\e[0m'
  C_BOLD=$'\e[1m'
  C_DIM=$'\e[2m'

  case "$theme" in
    juniper)
      # Classic Juniper Teal, Emerald & Crisp White
      C_BANNER=$'\e[1;96m'
      C_HEADER=$'\e[1;36m'
      C_BORDER=$'\e[36m'
      C_MENU_TXT=$'\e[0;37m'
      C_SEL=$'\e[1;30;106m'
      C_PROMPT=$'\e[1;96m'
      C_CMD=$'\e[1;34m'
      C_OK=$'\e[1;92m'
      C_WARN=$'\e[1;93m'
      C_ERR=$'\e[1;91m'
      ;;
    cyberpunk)
      # Neon Magenta, Electric Cyan & High-Voltage Yellow
      C_BANNER=$'\e[1;95m'
      C_HEADER=$'\e[1;96m'
      C_BORDER=$'\e[35m'
      C_MENU_TXT=$'\e[0;97m'
      C_SEL=$'\e[1;97;45m'
      C_PROMPT=$'\e[1;95m'
      C_CMD=$'\e[1;96m'
      C_OK=$'\e[1;92m'
      C_WARN=$'\e[1;93m'
      C_ERR=$'\e[1;91m'
      ;;
    matrix)
      # Phosphor Greens & Terminal Monochrome
      C_BANNER=$'\e[1;92m'
      C_HEADER=$'\e[1;32m'
      C_BORDER=$'\e[32m'
      C_MENU_TXT=$'\e[0;32m'
      C_SEL=$'\e[1;30;102m'
      C_PROMPT=$'\e[1;92m'
      C_CMD=$'\e[1;32m'
      C_OK=$'\e[1;92m'
      C_WARN=$'\e[1;93m'
      C_ERR=$'\e[1;91m'
      ;;
    amber)
      # Warm Retro CRT Gold & Amber
      C_BANNER=$'\e[1;93m'
      C_HEADER=$'\e[1;33m'
      C_BORDER=$'\e[33m'
      C_MENU_TXT=$'\e[0;33m'
      C_SEL=$'\e[1;30;103m'
      C_PROMPT=$'\e[1;93m'
      C_CMD=$'\e[1;33m'
      C_OK=$'\e[1;93m'
      C_WARN=$'\e[1;91m'
      C_ERR=$'\e[1;91m'
      ;;
    nord)
      # Arctic Blue, Frost Cyan & Slate
      C_BANNER=$'\e[1;94m'
      C_HEADER=$'\e[1;96m'
      C_BORDER=$'\e[34m'
      C_MENU_TXT=$'\e[0;37m'
      C_SEL=$'\e[1;30;104m'
      C_PROMPT=$'\e[1;94m'
      C_CMD=$'\e[1;36m'
      C_OK=$'\e[1;92m'
      C_WARN=$'\e[1;93m'
      C_ERR=$'\e[1;91m'
      ;;
    dracula)
      # Vampire Pink, Orchid & Mint
      C_BANNER=$'\e[1;95m'
      C_HEADER=$'\e[1;92m'
      C_BORDER=$'\e[35m'
      C_MENU_TXT=$'\e[0;97m'
      C_SEL=$'\e[1;30;105m'
      C_PROMPT=$'\e[1;92m'
      C_CMD=$'\e[1;95m'
      C_OK=$'\e[1;92m'
      C_WARN=$'\e[1;93m'
      C_ERR=$'\e[1;91m'
      ;;
    synthwave)
      # Sunset Orange, Hot Pink & Deep Violet
      C_BANNER=$'\e[1;38;5;208m'
      C_HEADER=$'\e[1;38;5;213m'
      C_BORDER=$'\e[38;5;99m'
      C_MENU_TXT=$'\e[0;38;5;223m'
      C_SEL=$'\e[1;30;48;5;208m'
      C_PROMPT=$'\e[1;38;5;213m'
      C_CMD=$'\e[1;38;5;208m'
      C_OK=$'\e[1;38;5;84m'
      C_WARN=$'\e[1;38;5;220m'
      C_ERR=$'\e[1;38;5;197m'
      ;;
    crimson)
      # Tactical Red Alert, Scarlet & Silver
      C_BANNER=$'\e[1;91m'
      C_HEADER=$'\e[1;31m'
      C_BORDER=$'\e[31m'
      C_MENU_TXT=$'\e[0;37m'
      C_SEL=$'\e[1;97;41m'
      C_PROMPT=$'\e[1;91m'
      C_CMD=$'\e[1;31m'
      C_OK=$'\e[1;92m'
      C_WARN=$'\e[1;93m'
      C_ERR=$'\e[1;91m'
      ;;
    ocean)
      # Deep Sea Blue, Turquoise & Seafoam
      C_BANNER=$'\e[1;38;5;39m'
      C_HEADER=$'\e[1;38;5;45m'
      C_BORDER=$'\e[38;5;27m'
      C_MENU_TXT=$'\e[0;38;5;159m'
      C_SEL=$'\e[1;30;48;5;45m'
      C_PROMPT=$'\e[1;38;5;39m'
      C_CMD=$'\e[1;38;5;75m'
      C_OK=$'\e[1;38;5;49m'
      C_WARN=$'\e[1;38;5;221m'
      C_ERR=$'\e[1;38;5;203m'
      ;;
    solarized)
      # Warm Gold, Deep Cyan & Base Sand
      C_BANNER=$'\e[1;33m'
      C_HEADER=$'\e[1;36m'
      C_BORDER=$'\e[34m'
      C_MENU_TXT=$'\e[0;37m'
      C_SEL=$'\e[1;30;43m'
      C_PROMPT=$'\e[1;36m'
      C_CMD=$'\e[1;34m'
      C_OK=$'\e[1;32m'
      C_WARN=$'\e[1;33m'
      C_ERR=$'\e[1;31m'
      ;;
    mono)
      # Plain Text / No ANSI Colors
      C_RESET=$'\e[0m'
      C_BOLD=$'\e[1m'
      C_DIM=$'\e[2m'
      C_BANNER=""
      C_HEADER=""
      C_BORDER=""
      C_MENU_TXT=""
      C_SEL=$'\e[7m'
      C_PROMPT=""
      C_CMD=""
      C_OK=""
      C_WARN=""
      C_ERR=""
      ;;
    *)
      CURRENT_THEME="$DEFAULT_THEME"
      apply_theme "$DEFAULT_THEME"
      return
      ;;
  esac
  CURRENT_THEME="$theme"
}

# Cursor helpers
hide_cursor() { printf "\e[?25l"; }
show_cursor() { printf "\e[?25h"; }

# Read a single navigation keypress (arrows, j/k, Enter, q, Esc)
read_key() {
  local key rest
  IFS= read -rsn1 key || { echo "QUIT"; return; }
  if [[ "$key" == $'\e' ]]; then
    IFS= read -rsn2 -t 0.05 rest || true
    # Drain trailing '~' if a function/paging key like PgUp/PgDn was pressed
    if [[ "$rest" =~ ^\[[0-9]$ ]]; then
      IFS= read -rsn2 -t 0.01 _ || true
    fi
    case "$rest" in
      "[A"|"OA") echo "UP" ;;
      "[B"|"OB") echo "DOWN" ;;
      "")        echo "ESC" ;;
      *)         echo "OTHER" ;;
    esac
  elif [[ "$key" == "" ]]; then
    echo "ENTER"
  elif [[ "$key" == "k" || "$key" == "K" ]]; then
    echo "UP"
  elif [[ "$key" == "j" || "$key" == "J" ]]; then
    echo "DOWN"
  elif [[ "$key" == "q" || "$key" == "Q" ]]; then
    echo "QUIT"
  else
    echo "OTHER"
  fi
}

# Target ASCII banner lines (6 rows x 78 cols)
BANNER_ART=(
  '     _             _                 __  __                                   '
  '    | |_   _ _ __ (_)_ __   ___ _ __|  \/  | __ _ _ __   __ _  __ _  ___ _ __ '
  ' _  | | | | | '\''_ \| | '\''_ \ / _ \ '\''__| |\/| |/ _` | '\''_ \ / _` |/ _` |/ _ \ '\''__|'
  '| |_| | |_| | | | | | |_) |  __/ |  | |  | | (_| | | | | (_| | (_| |  __/ |   '
  ' \___/ \__,_|_| |_|_| .__/ \___|_|  |_|  |_|\__,_|_| |_|\__,_|\__, |\___|_|   '
  '                    |_|                                       |___/           '
)

# Render static ASCII banner
show_banner() {
  local line
  printf "%s" "${C_BANNER}"
  for line in "${BANNER_ART[@]}"; do
    printf "\e[2K%s\n" "$line"
  done
  printf "%s" "${C_RESET}"
  printf "\e[2K%s  EX3300-48P Switch Control & Health Monitor   %s[Theme: %s]%s\n" \
    "${C_HEADER}" "${C_DIM}" "${CURRENT_THEME}" "${C_RESET}"
  printf "\e[2K%s==============================================================================%s\n" \
    "${C_BORDER}" "${C_RESET}"
}

# Startup animation: clears screen and assembles JuniperManager ASCII art at row 1, col 1
animate_banner() {
  if (( SKIP_ANIM == 1 )) || [[ ! -t 1 ]]; then
    clear
    show_banner
    return
  fi

  local width=78
  local height=6
  local center=39
  local step r c ch target_line rendered_line dist reach
  local dash_str="------------------------------------------------------------------------------"
  local rule_str="=============================================================================="
  local space_str="                                                                              "

  clear
  hide_cursor

  # Phase 1 (13 frames): Horizontal dashes and vertical line markers converge smoothly from both edges
  for (( step = 1; step <= 13; step++ )); do
    (( reach = step * 3 ))
    (( reach > center )) && reach=$center
    printf "\e[H"

    for (( r = 0; r < height; r++ )); do
      local left_seg="" mid_seg="" right_seg=""
      local mid_len=$(( width - reach * 2 ))
      (( mid_len < 0 )) && mid_len=0

      if (( r == 0 || r == 5 )); then
        left_seg="${dash_str:0:reach}"
        right_seg="${dash_str:0:reach}"
      else
        if (( reach > 2 )); then
          left_seg="${dash_str:0:reach-1}|"
          right_seg="|${dash_str:0:reach-1}"
        else
          left_seg="${dash_str:0:reach}"
          right_seg="${dash_str:0:reach}"
        fi
      fi
      mid_seg="${space_str:0:mid_len}"
      printf "\e[2K%s%s%s%s%s%s\n" \
        "${C_DIM}${C_BORDER}" "$left_seg" "${C_RESET}" "$mid_seg" "${C_DIM}${C_BORDER}" "$right_seg${C_RESET}"
    done

    printf "\e[2K%s  Initializing JuniperManager interface...%s\n" "${C_DIM}" "${C_RESET}"
    printf "\e[2K%s%s%s%s\n" "${C_BORDER}" "${rule_str:0:reach}" "${space_str:0:width-reach*2}" "${rule_str:0:reach}${C_RESET}"
    sleep 0.045
  done

  # Phase 2 (22 frames): Wireframe lines & dashes coalesce outward from center into solid glyphs
  for (( step = 1; step <= 22; step++ )); do
    local threshold=$(( step * 2 ))
    printf "\e[H"

    for (( r = 0; r < height; r++ )); do
      target_line="${BANNER_ART[$r]}"
      rendered_line=""
      local row_offset=$(( r < 3 ? (2 - r) : (r - 3) ))

      for (( c = 0; c < width; c++ )); do
        ch="${target_line:c:1}"
        dist=$(( c > center ? c - center : center - c ))
        (( dist += row_offset * 2 ))

        if (( dist <= threshold )); then
          # Crystallized final character
          if [[ "$ch" == " " ]]; then
            rendered_line+=" "
          else
            rendered_line+="${C_BANNER}${ch}${C_RESET}"
          fi
        elif (( dist <= threshold + 6 )); then
          # Active wireframe frontier: dashes & lines snapping into shape
          if [[ "$ch" == "_" || "$ch" == "-" || "$ch" == "." || "$ch" == "," ]]; then
            rendered_line+="${C_DIM}${C_BORDER}-${C_RESET}"
          elif [[ "$ch" != " " ]]; then
            if (( (c + step) % 2 == 0 )); then
              rendered_line+="${C_DIM}${C_BORDER}|${C_RESET}"
            else
              rendered_line+="${C_DIM}${C_BORDER}-${C_RESET}"
            fi
          else
            if (( (c + r + step) % 5 == 0 )); then
              rendered_line+="${C_DIM}${C_BORDER}-${C_RESET}"
            else
              rendered_line+=" "
            fi
          fi
        else
          # Outer horizontal dash guides shrinking inward
          local guide_limit=$(( 42 - step ))
          local v_offset=$(( (step * 3) / 2 ))
          if (( (r == 0 || r == 5) && dist <= guide_limit )); then
            rendered_line+="${C_DIM}${C_BORDER}-${C_RESET}"
          elif (( (c == center - v_offset || c == center + v_offset) && step < 16 )); then
            rendered_line+="${C_DIM}${C_BORDER}|${C_RESET}"
          else
            rendered_line+=" "
          fi
        fi
      done
      printf "\e[2K%s\n" "$rendered_line"
    done

    local bar_fill=$(( (step * width) / 22 ))
    (( bar_fill > width )) && bar_fill=$width
    printf "\e[2K%s  EX3300-48P Switch Control & Health Monitor   %s[Theme: %s]%s\n" \
      "${C_HEADER}" "${C_DIM}" "${CURRENT_THEME}" "${C_RESET}"
    printf "\e[2K%s%s%s\n" "${C_BORDER}" "${rule_str:0:bar_fill}" "${C_RESET}"
    sleep 0.042
  done

  # Final clean frame locked at row 1, col 1
  printf "\e[H"
  show_banner
  show_cursor
}

# Clean up background SSH socket and restore cursor on exit
cleanup() {
  show_cursor
  if [[ -S "$CTRL_SOCKET" ]]; then
    ssh -S "$CTRL_SOCKET" -O exit "${SWITCH_USER}@${SWITCH_IP}" >/dev/null 2>&1
  fi
}
trap cleanup EXIT INT TERM

# Trim leading and trailing whitespace
trim_ws() {
  local s="$1"
  s="${s#"${s%%[![:space:]]*}"}"
  s="${s%"${s##*[![:space:]]}"}"
  printf "%s" "$s"
}

# Load saved connection defaults from ~/.juniperManager (safe key=value parser)
load_config() {
  [[ -f "$CONFIG_FILE" ]] || return 0
  local line key value
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%$'\r'}"
    [[ -z "$line" || "$line" =~ ^[[:space:]]*# ]] && continue
    [[ "$line" != *=* ]] && continue
    key=$(trim_ws "${line%%=*}")
    value=$(trim_ws "${line#*=}")
    if (( ${#value} >= 2 )) && [[ ( "$value" == \"*\" && "$value" == *\" ) || ( "$value" == \'*\' && "$value" == *\' ) ]]; then
      value="${value:1:${#value}-2}"
    fi
    case "$key" in
      SWITCH_USER) SWITCH_USER="$value"; SAVED_USER="$value" ;;
      SWITCH_IP)   SWITCH_IP="$value"; SAVED_IP="$value" ;;
    esac
  done < "$CONFIG_FILE"
}

# Save SWITCH_USER and SWITCH_IP to ~/.juniperManager
save_config() {
  {
    printf "SWITCH_USER=%s\n" "$SWITCH_USER"
    printf "SWITCH_IP=%s\n" "$SWITCH_IP"
  } > "$CONFIG_FILE"
  chmod 600 "$CONFIG_FILE" 2>/dev/null || true
  SAVED_USER="$SWITCH_USER"
  SAVED_IP="$SWITCH_IP"
}

# Prompt for switch username and IP, using saved dotfile defaults when available
prompt_connection() {
  local input_user="" input_ip=""

  if [[ -n "$SWITCH_USER" ]]; then
    read -r -p "${C_PROMPT}Switch Username [${SWITCH_USER}]: ${C_RESET}" input_user || { echo ""; exit 1; }
    input_user=$(trim_ws "$input_user")
    SWITCH_USER="${input_user:-$SWITCH_USER}"
  else
    while [[ -z "$SWITCH_USER" ]]; do
      read -r -p "${C_PROMPT}Switch Username: ${C_RESET}" input_user || { echo ""; exit 1; }
      input_user=$(trim_ws "$input_user")
      if [[ -n "$input_user" ]]; then
        SWITCH_USER="$input_user"
      else
        printf "%sUsername is required.%s\n" "${C_ERR}" "${C_RESET}"
      fi
    done
  fi

  if [[ -n "$SWITCH_IP" ]]; then
    read -r -p "${C_PROMPT}Switch IP [${SWITCH_IP}]: ${C_RESET}" input_ip || { echo ""; exit 1; }
    input_ip=$(trim_ws "$input_ip")
    SWITCH_IP="${input_ip:-$SWITCH_IP}"
  else
    while [[ -z "$SWITCH_IP" ]]; do
      read -r -p "${C_PROMPT}Switch IP: ${C_RESET}" input_ip || { echo ""; exit 1; }
      input_ip=$(trim_ws "$input_ip")
      if [[ -n "$input_ip" ]]; then
        SWITCH_IP="$input_ip"
      else
        printf "%sIP address is required.%s\n" "${C_ERR}" "${C_RESET}"
      fi
    done
  fi
}

# Save dotfile automatically on first setup, or offer to update when values changed
maybe_save_config() {
  if [[ ! -f "$CONFIG_FILE" || -z "$SAVED_USER" || -z "$SAVED_IP" ]]; then
    save_config
    printf "%s[OK]%s Saved defaults to %s.\n" "${C_OK}" "${C_RESET}" "$CONFIG_FILE"
  elif [[ "$SWITCH_USER" != "$SAVED_USER" || "$SWITCH_IP" != "$SAVED_IP" ]]; then
    local update_cfg=""
    read -r -p "${C_PROMPT}Update saved defaults in ${CONFIG_FILE}? [y/N]: ${C_RESET}" update_cfg || true
    if [[ "$update_cfg" =~ ^[Yy]$ ]]; then
      save_config
      printf "%s[OK]%s Updated defaults in %s.\n" "${C_OK}" "${C_RESET}" "$CONFIG_FILE"
    fi
  fi
}

# Establish a persistent master SSH connection
connect_switch() {
  printf "%sConnecting to Juniper switch at %s@%s...%s\n" "${C_DIM}" "${SWITCH_USER}" "${SWITCH_IP}" "${C_RESET}"
  if ssh -M -S "$CTRL_SOCKET" -f -N -o ConnectTimeout=5 -o ControlPersist=10m "${SWITCH_USER}@${SWITCH_IP}"; then
    printf "%s[OK]%s Connected.\n" "${C_OK}" "${C_RESET}"
  else
    printf "%s[ERROR]%s Could not connect to %s@%s.\n" "${C_ERR}" "${C_RESET}" "${SWITCH_USER}" "${SWITCH_IP}"
    echo "Check that the switch is reachable and SSH is enabled."
    exit 1
  fi
}

# Colorize common port status keywords in CLI output when colors are enabled
highlight_output() {
  if [[ "$CURRENT_THEME" == "mono" ]]; then
    cat
  else
    sed -E \
      -e "s/\b(up|unblocked|Forwarding|FWD|Active)\b/${C_OK}\1${C_RESET}/g" \
      -e "s/\b(down|blocked by STP|Blocking|BLK|Disabled|Fault)\b/${C_ERR}\1${C_RESET}/g"
  fi
}

# Run a Junos CLI command over the persistent SSH connection (safely single-quoted for remote shell)
run_junos() {
  local cmd="$1"
  local escaped_cmd="${cmd//\'/\'\\\'\'}"
  echo ""
  printf "%s>>> Running: %s%s\n" "${C_CMD}" "$cmd" "${C_RESET}"
  printf "%s------------------------------------------------------------------------------%s\n" "${C_BORDER}" "${C_RESET}"
  ssh -S "$CTRL_SOCKET" "${SWITCH_USER}@${SWITCH_IP}" "cli -c '${escaped_cmd}'" | highlight_output
  printf "%s------------------------------------------------------------------------------%s\n" "${C_BORDER}" "${C_RESET}"
}

# Pause after command output before redrawing menu
pause_return() {
  echo ""
  read -r -p "${C_PROMPT}Press Enter to return to the menu...${C_RESET}" _
}

# Validate port number input (0-47)
prompt_port() {
  local prompt_msg="$1"
  local port_num
  read -r -p "${C_PROMPT}${prompt_msg}${C_RESET}" port_num
  if [[ ! "$port_num" =~ ^[0-9]+$ ]] || (( port_num < 0 || port_num > 47 )); then
    printf "%sInvalid port number. Please enter a number between 0 and 47.%s\n" "${C_ERR}" "${C_RESET}" >&2
    return 1
  fi
  echo "$port_num"
}

# Inspect a single port (0-47) with link, cable errors, PoE, and protocol overrides
inspect_port() {
  local port_num
  port_num=$(prompt_port "Enter port number to inspect (0-47): ") || return

  local iface="ge-0/0/${port_num}"
  run_junos "show interfaces ${iface} terse"
  run_junos "show interfaces ${iface} extensive | match \"Physical interface|Speed:|Errors:|CRC\""
  run_junos "show ethernet-switching interfaces ${iface}.0"
  run_junos "show poe interface ${iface}"

  echo ""
  printf "%s>>> Checking protocol overrides for %s (and %s.0):%s\n" "${C_CMD}" "${iface}" "${iface}" "${C_RESET}"
  printf "%s------------------------------------------------------------------------------%s\n" "${C_BORDER}" "${C_RESET}"
  local proto_matches
  proto_matches=$(ssh -S "$CTRL_SOCKET" "${SWITCH_USER}@${SWITCH_IP}" \
    'cli -c "show configuration protocols | display set"' 2>/dev/null | \
    grep -E "interface ${iface}(\.0)?([[:space:]]|$)" || true)
  if [[ -n "$proto_matches" ]]; then
    printf "%s\n" "$proto_matches"
  else
    printf "%s(No protocol overrides — standard RSTP and LLDP active)%s\n" "${C_DIM}" "${C_RESET}"
  fi
  printf "%s------------------------------------------------------------------------------%s\n" "${C_BORDER}" "${C_RESET}"
}

# View Layer 2 MAC forwarding table and Layer 3 ARP cache (read-only)
view_mac_arp_caches() {
  echo ""
  printf "%s>>> Viewing Layer 2 MAC Table & Layer 3 ARP Cache (Read-Only)...%s\n" "${C_HEADER}" "${C_RESET}"
  run_junos "show ethernet-switching table"
  run_junos "show arp"
}

# Flush Layer 2 MAC forwarding table and Layer 3 ARP cache after topology changes
flush_topology_caches() {
  echo ""
  printf "%s>>> Flushing Layer 2 MAC table & Layer 3 ARP cache...%s\n" "${C_HEADER}" "${C_RESET}"
  run_junos "clear ethernet-switching table"
  run_junos "clear arp"
  printf "%s[OK]%s Stale MAC and ARP entries cleared. Verifying fresh ARP & MAC learning:\n" "${C_OK}" "${C_RESET}"
  run_junos "show arp"
  run_junos "show ethernet-switching table"
}

# Inspect STP Root Bridge status, check for blocked ports, and optionally restart protocol migration
check_stp_topology() {
  echo ""
  printf "%s>>> Checking Spanning Tree (RSTP) Root Bridge & Port Roles...%s\n" "${C_HEADER}" "${C_RESET}"
  printf "%sTip: If Root ID equals Bridge ID, this Juniper switch has elected itself Root Bridge.%s\n" "${C_DIM}" "${C_RESET}"
  run_junos "show spanning-tree bridge"
  run_junos "show spanning-tree interface"

  echo ""
  local retrigger
  read -r -p "${C_PROMPT}Re-trigger RSTP protocol migration on active STP ports now? [y/N]: ${C_RESET}" retrigger
  if [[ "$retrigger" =~ ^[yY]$ ]]; then
    run_junos "clear spanning-tree protocol-migration"
    printf "%s[OK]%s RSTP protocol migration triggered.\n" "${C_OK}" "${C_RESET}"
  fi
}

# Bounce a port's physical data link (carrier) without cutting PoE power
bounce_port_link() {
  local port_num
  port_num=$(prompt_port "Enter port number to bounce data link (0-47): ") || return

  local iface="ge-0/0/${port_num}"
  echo ""
  printf "%sCurrent link & PoE state for %s:%s\n" "${C_HEADER}" "${iface}" "${C_RESET}"
  run_junos "show interfaces ${iface} terse"
  run_junos "show poe interface ${iface}"

  printf "%sNOTE: This resets Ethernet link/DHCP on %s for 3 seconds (PoE stays ON).%s\n" \
    "${C_WARN}" "${iface}" "${C_RESET}"
  local confirm
  read -r -p "${C_PROMPT}Type BOUNCE to reset data link on ${iface}: ${C_RESET}" confirm
  if [[ "$confirm" != "BOUNCE" ]]; then
    printf "%sCancelled. No changes made.%s\n" "${C_DIM}" "${C_RESET}"
    return
  fi

  echo ""
  printf "%s>>> Bringing data link down on %s...%s\n" "${C_CMD}" "${iface}" "${C_RESET}"
  ssh -S "$CTRL_SOCKET" "${SWITCH_USER}@${SWITCH_IP}" "cli -c 'configure; set interfaces ${iface} disable; commit and-quit'"

  printf "%s>>> Waiting 3 seconds for downstream link-loss detection...%s\n" "${C_DIM}" "${C_RESET}"
  sleep 3

  printf "%s>>> Bringing data link back up on %s...%s\n" "${C_CMD}" "${iface}" "${C_RESET}"
  ssh -S "$CTRL_SOCKET" "${SWITCH_USER}@${SWITCH_IP}" "cli -c 'configure; delete interfaces ${iface} disable; commit and-quit'"

  printf "%s[OK]%s Data link bounced. Verifying interface state:\n" "${C_OK}" "${C_RESET}"
  run_junos "show interfaces ${iface} terse"
}

# Toggle a physical port on or off as a "dumb" port (RSTP + LLDP disabled)
toggle_dumb_port() {
  local port_num
  port_num=$(prompt_port "Enter port number to toggle Dumb Mode (0-47): ") || return

  local iface="ge-0/0/${port_num}"
  local all_proto_cfg rstp_lines lldp_lines rstp_off="no" lldp_off="no" target_action=""

  printf "\n%sChecking current protocol state on %s...%s\n" "${C_DIM}" "${iface}" "${C_RESET}"
  all_proto_cfg=$(ssh -S "$CTRL_SOCKET" "${SWITCH_USER}@${SWITCH_IP}" \
    'cli -c "show configuration protocols | display set"' 2>/dev/null || true)

  # Match both ge-0/0/X and Junos-normalized ge-0/0/X.0 forms
  rstp_lines=$(printf "%s\n" "$all_proto_cfg" | grep -E "^set protocols rstp interface ${iface}(\.0)? disable([[:space:]]|$)" || true)
  lldp_lines=$(printf "%s\n" "$all_proto_cfg" | grep -E "^set protocols lldp interface ${iface}(\.0)? disable([[:space:]]|$)" || true)

  [[ -n "$rstp_lines" ]] && rstp_off="yes"
  [[ -n "$lldp_lines" ]] && lldp_off="yes"

  printf "%s------------------------------------------------------------------------------%s\n" "${C_BORDER}" "${C_RESET}"
  printf "  Interface : %s%s%s\n" "${C_BOLD}" "${iface}" "${C_RESET}"
  printf "  RSTP      : %s\n" "$([[ "$rstp_off" == "yes" ]] && echo "${C_WARN}Disabled${C_RESET}" || echo "${C_OK}Enabled (Default)${C_RESET}")"
  printf "  LLDP      : %s\n" "$([[ "$lldp_off" == "yes" ]] && echo "${C_WARN}Disabled${C_RESET}" || echo "${C_OK}Enabled (Default)${C_RESET}")"
  printf "%s------------------------------------------------------------------------------%s\n" "${C_BORDER}" "${C_RESET}"

  if [[ "$rstp_off" == "yes" && "$lldp_off" == "yes" ]]; then
    printf "Current state: %sDUMB PORT%s (RSTP & LLDP both disabled).\n" "${C_WARN}" "${C_RESET}"
    target_action="disable_dumb"
  elif [[ "$rstp_off" == "no" && "$lldp_off" == "no" ]]; then
    printf "Current state: %sSTANDARD PORT%s (RSTP & LLDP active).\n" "${C_OK}" "${C_RESET}"
    target_action="enable_dumb"
  else
    printf "Current state: %sPARTIAL OVERRIDE%s (only one protocol is disabled).\n" "${C_WARN}" "${C_RESET}"
    echo "  1) Enable Dumb Mode  (disable both RSTP and LLDP + set access mode)"
    echo "  2) Disable Dumb Mode (re-enable both RSTP and LLDP)"
    local p_choice
    read -r -p "${C_PROMPT}Choose action [1-2]: ${C_RESET}" p_choice
    case "$p_choice" in
      1) target_action="enable_dumb" ;;
      2) target_action="disable_dumb" ;;
      *) printf "%sCancelled.%s\n" "${C_DIM}" "${C_RESET}"; return ;;
    esac
  fi

  local junos_cmds=""
  if [[ "$target_action" == "enable_dumb" ]]; then
    printf "\n%sPlanned change -> ENABLE Dumb Mode on %s:%s\n" "${C_HEADER}" "${iface}" "${C_RESET}"
    echo "  set interfaces ${iface} unit 0 family ethernet-switching port-mode access"
    echo "  set protocols rstp interface ${iface} disable"
    echo "  set protocols lldp interface ${iface} disable"
    junos_cmds="configure; set interfaces ${iface} unit 0 family ethernet-switching port-mode access; set protocols rstp interface ${iface} disable; set protocols lldp interface ${iface} disable; commit and-quit"
  else
    printf "\n%sPlanned change -> DISABLE Dumb Mode (restore RSTP & LLDP) on %s:%s\n" "${C_HEADER}" "${iface}" "${C_RESET}"
    local del_cmds=()
    local line
    while IFS= read -r line; do
      if [[ -n "$line" ]]; then
        local del_line="${line/#set /delete }"
        del_line="${del_line% disable}"
        del_cmds+=("$del_line")
        echo "  $del_line"
      fi
    done <<< "${rstp_lines}"$'\n'"${lldp_lines}"

    if (( ${#del_cmds[@]} == 0 )); then
      printf "%sNothing to delete on %s.%s\n" "${C_DIM}" "${iface}" "${C_RESET}"
      return
    fi

    local joined_deletes=""
    for line in "${del_cmds[@]}"; do
      joined_deletes="${joined_deletes}${line}; "
    done
    junos_cmds="configure; ${joined_deletes}commit and-quit"
  fi

  echo ""
  local confirm
  read -r -p "${C_PROMPT}Type YES to commit this change to ${iface}: ${C_RESET}" confirm
  if [[ "$confirm" != "YES" ]]; then
    printf "%sCancelled. No configuration changes committed.%s\n" "${C_DIM}" "${C_RESET}"
    return
  fi

  echo ""
  printf "%s>>> Committing configuration on %s...%s\n" "${C_CMD}" "${iface}" "${C_RESET}"
  ssh -S "$CTRL_SOCKET" "${SWITCH_USER}@${SWITCH_IP}" "cli -c '${junos_cmds}'"

  printf "%s[OK]%s Configuration committed. Verifying %s:\n" "${C_OK}" "${C_RESET}" "${iface}"
  run_junos "show ethernet-switching interfaces ${iface}.0"
}

# Save a timestamped set-format configuration backup locally
backup_config() {
  local backup_file="juniper_backup_$(date +%Y%m%d_%H%M%S).txt"
  echo ""
  printf "%s>>> Backing up full switch configuration to ./%s...%s\n" "${C_CMD}" "${backup_file}" "${C_RESET}"
  if ssh -S "$CTRL_SOCKET" "${SWITCH_USER}@${SWITCH_IP}" 'cli -c "show configuration | display set"' > "$backup_file" && [[ -s "$backup_file" ]]; then
    local line_count
    line_count=$(wc -l < "$backup_file")
    printf "%s[OK]%s Saved %s configuration lines to %s.\n" "${C_OK}" "${C_RESET}" "${line_count}" "${backup_file}"
  else
    rm -f "$backup_file"
    printf "%s[ERROR]%s Backup failed or returned empty output.\n" "${C_ERR}" "${C_RESET}"
  fi
}

# Power-cycle PoE on a specific port (0-47) with explicit confirmation
cycle_poe_port() {
  local port_num
  port_num=$(prompt_port "Enter PoE port number to power-cycle (0-47): ") || return

  local iface="ge-0/0/${port_num}"
  echo ""
  printf "%sCurrent PoE status for %s:%s\n" "${C_HEADER}" "${iface}" "${C_RESET}"
  run_junos "show poe interface ${iface}"

  printf "%sWARNING: This will cut power to whatever device is plugged into %s for 5 seconds.%s\n" \
    "${C_WARN}" "${iface}" "${C_RESET}"
  local confirm
  read -r -p "${C_PROMPT}Type REBOOT to confirm power-cycling ${iface}: ${C_RESET}" confirm
  if [[ "$confirm" != "REBOOT" ]]; then
    printf "%sCancelled. No changes made.%s\n" "${C_DIM}" "${C_RESET}"
    return
  fi

  echo ""
  printf "%s>>> Disabling PoE on %s...%s\n" "${C_CMD}" "${iface}" "${C_RESET}"
  ssh -S "$CTRL_SOCKET" "${SWITCH_USER}@${SWITCH_IP}" "cli -c 'configure; set poe interface ${iface} disable; commit and-quit'"

  printf "%s>>> Waiting 5 seconds for device power drain...%s\n" "${C_DIM}" "${C_RESET}"
  sleep 5

  printf "%s>>> Re-enabling PoE on %s...%s\n" "${C_CMD}" "${iface}" "${C_RESET}"
  ssh -S "$CTRL_SOCKET" "${SWITCH_USER}@${SWITCH_IP}" "cli -c 'configure; delete poe interface ${iface} disable; commit and-quit'"

  printf "%s[OK]%s PoE power-cycle complete. Verifying port status:\n" "${C_OK}" "${C_RESET}"
  run_junos "show poe interface ${iface}"
}

# Arrow-key theme picker (11 themes)
select_theme() {
  local theme_ids=(
    "juniper"
    "cyberpunk"
    "matrix"
    "amber"
    "nord"
    "dracula"
    "synthwave"
    "crimson"
    "ocean"
    "solarized"
    "mono"
  )
  local theme_labels=(
    "juniper    — Teal, Emerald & White (Default)"
    "cyberpunk  — Neon Magenta, Cyan & Yellow"
    "matrix     — Phosphor Green Terminal"
    "amber      — Warm Retro CRT Gold"
    "nord       — Arctic Blue & Frost"
    "dracula    — Vampire Pink, Orchid & Mint"
    "synthwave  — Sunset Orange, Hot Pink & Violet"
    "crimson    — Tactical Red Alert & Silver"
    "ocean      — Deep Sea Blue & Turquoise"
    "solarized  — Warm Gold, Deep Cyan & Slate"
    "mono       — Plain Text / No Colors"
  )
  local t_idx=0 i
  for i in "${!theme_ids[@]}"; do
    [[ "${theme_ids[$i]}" == "$CURRENT_THEME" ]] && t_idx=$i
  done

  echo ""
  hide_cursor
  local drawn=0
  while true; do
    if (( drawn == 1 )); then
      printf "\e[13A"
    fi
    printf "\e[2K%s--- Select Color Theme ---%s\n" "${C_HEADER}" "${C_RESET}"
    for i in "${!theme_labels[@]}"; do
      if (( i == t_idx )); then
        printf "\e[2K  %s ▶ %s %s\n" "${C_SEL}" "${theme_labels[$i]}" "${C_RESET}"
      else
        printf "\e[2K    %s%s%s\n" "${C_MENU_TXT}" "${theme_labels[$i]}" "${C_RESET}"
      fi
    done
    printf "\e[2K%s  [↑/↓] Move   [Enter] Apply   [Esc] Cancel%s\n" "${C_DIM}" "${C_RESET}"
    drawn=1

    case "$(read_key)" in
      UP)    (( t_idx = (t_idx - 1 + ${#theme_ids[@]}) % ${#theme_ids[@]} )) ;;
      DOWN)  (( t_idx = (t_idx + 1) % ${#theme_ids[@]} )) ;;
      ENTER)
        apply_theme "${theme_ids[$t_idx]}"
        printf "%s\n" "$CURRENT_THEME" > "$THEME_FILE"
        show_cursor
        printf "\n%s[OK]%s Theme switched to '%s' and saved.\n" "${C_OK}" "${C_RESET}" "$CURRENT_THEME"
        return
        ;;
      ESC|QUIT)
        show_cursor
        printf "\n%sTheme unchanged.%s\n" "${C_DIM}" "${C_RESET}"
        return
        ;;
    esac
  done
}

# Render one selectable row in the main menu
render_row() {
  local idx="$1" active="$2" text="$3"
  if (( idx == active )); then
    printf "\e[2K  %s ▶ %-72s %s\n" "${C_SEL}" "$text" "${C_RESET}"
  else
    printf "\e[2K    %s%s%s\n" "${C_MENU_TXT}" "$text" "${C_RESET}"
  fi
}

# Render the full 28-line interactive menu block
MENU_LINES=28
render_main_menu() {
  local active="$1"
  local items=(
    "All Ports: Switching & STP Status (up/down, VLAN, blocked/unblocked)"
    "All Ports: Physical Link Summary (ge-0/0/0 to ge-0/0/47)"
    "10G SFP+ Uplink Ports (xe-0/1/0 to xe-0/1/3)"
    "MAC Address Table (See which device is on each port)"
    "View MAC & ARP Caches (Layer 2 MAC & Layer 3 ARP tables)"
    "Inspect a Specific Port (0-47: Link, Errors/CRC, PoE, RSTP/LLDP)"
    "All Ports: PoE Power Draw per Port"
    "Total PoE Power Budget (Controller)"
    "Chassis Temperatures & Fan Status"
    "Flush MAC & ARP Caches (Propagate cable/topology moves)"
    "STP Root Bridge & Blocked Port Check (+ Protocol Migration)"
    "Bounce Port Data Link (0-47: Renew DHCP without cutting PoE)"
    "Spanning Tree (STP) Interface Details"
    "Show 'Dumb' Port & Protocol Config (RSTP, LLDP, IGMP overrides)"
    "Toggle 'Dumb' Mode on a Port (Enable/Disable RSTP & LLDP)"
    "Backup Switch Config to Local File"
    "Power-Cycle a PoE Port (Reboot camera/AP)"
    "Change Color Theme (Current: ${CURRENT_THEME})"
    "Quit"
  )

  printf "\e[2K%s--- Port & Link Views ---%s\n" "${C_HEADER}" "${C_RESET}"
  render_row 0 "$active" "${items[0]}"
  render_row 1 "$active" "${items[1]}"
  render_row 2 "$active" "${items[2]}"
  render_row 3 "$active" "${items[3]}"
  render_row 4 "$active" "${items[4]}"
  render_row 5 "$active" "${items[5]}"
  printf "\e[2K\n"
  printf "\e[2K%s--- PoE & Hardware Health ---%s\n" "${C_HEADER}" "${C_RESET}"
  render_row 6 "$active" "${items[6]}"
  render_row 7 "$active" "${items[7]}"
  render_row 8 "$active" "${items[8]}"
  printf "\e[2K\n"
  printf "\e[2K%s--- Topology & Cache Refresh ---%s\n" "${C_HEADER}" "${C_RESET}"
  render_row 9  "$active" "${items[9]}"
  render_row 10 "$active" "${items[10]}"
  render_row 11 "$active" "${items[11]}"
  printf "\e[2K\n"
  printf "\e[2K%s--- Protocols, Admin & Appearance ---%s\n" "${C_HEADER}" "${C_RESET}"
  render_row 12 "$active" "${items[12]}"
  render_row 13 "$active" "${items[13]}"
  render_row 14 "$active" "${items[14]}"
  render_row 15 "$active" "${items[15]}"
  render_row 16 "$active" "${items[16]}"
  render_row 17 "$active" "${items[17]}"
  render_row 18 "$active" "${items[18]}"
  printf "\e[2K\n"
  printf "\e[2K%s  [↑/↓ or j/k] Navigate    [Enter] Select    [q / Esc] Quit%s\n" "${C_DIM}" "${C_RESET}"
}

# Main execution
load_config
apply_theme "$CURRENT_THEME"
animate_banner

prompt_connection
connect_switch
maybe_save_config

selected=0
total_items=19

while true; do
  clear
  show_banner
  echo ""
  hide_cursor
  drawn=0

  while true; do
    if (( drawn == 1 )); then
      printf "\e[${MENU_LINES}A"
    fi
    render_main_menu "$selected"
    drawn=1

    case "$(read_key)" in
      UP)
        (( selected = (selected - 1 + total_items) % total_items ))
        ;;
      DOWN)
        (( selected = (selected + 1) % total_items ))
        ;;
      ENTER)
        show_cursor
        break
        ;;
      QUIT|ESC)
        show_cursor
        echo ""
        printf "%sClosing connection and exiting.%s\n" "${C_DIM}" "${C_RESET}"
        exit 0
        ;;
    esac
  done

  case "$selected" in
    0)  run_junos "show ethernet-switching interfaces"; pause_return ;;
    1)  run_junos "show interfaces terse | match ge-0/0/"; pause_return ;;
    2)  run_junos "show interfaces terse | match xe-0/1/"; pause_return ;;
    3)  run_junos "show ethernet-switching table"; pause_return ;;
    4)  view_mac_arp_caches; pause_return ;;
    5)  inspect_port; pause_return ;;
    6)  run_junos "show poe interface"; pause_return ;;
    7)  run_junos "show poe controller"; pause_return ;;
    8)  run_junos "show chassis environment"; pause_return ;;
    9)  flush_topology_caches; pause_return ;;
    10) check_stp_topology; pause_return ;;
    11) bounce_port_link; pause_return ;;
    12) run_junos "show spanning-tree interface"; pause_return ;;
    13) run_junos "show configuration protocols | display set"; pause_return ;;
    14) toggle_dumb_port; pause_return ;;
    15) backup_config; pause_return ;;
    16) cycle_poe_port; pause_return ;;
    17) select_theme ;;
    18) echo ""; printf "%sClosing connection and exiting.%s\n" "${C_DIM}" "${C_RESET}"; exit 0 ;;
  esac
done
