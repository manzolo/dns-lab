#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════════
# DNS Server Lab - Interactive Workshop
# ═══════════════════════════════════════════════════════════════════════════════
# A hands-on learning experience where you practice DNS commands
# and understand what each one does.
# ═══════════════════════════════════════════════════════════════════════════════

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
WHITE='\033[1;37m'
DIM='\033[2m'
BOLD='\033[1m'
NC='\033[0m'

# Symbols
ARROW="${CYAN}→${NC}"
INFO="${BLUE}ℹ${NC}"
CHECK="${GREEN}✓${NC}"
BOOK="${MAGENTA}📖${NC}"
KEYBOARD="${YELLOW}⌨${NC}"
BULB="${YELLOW}💡${NC}"

# Load configuration
source "$PROJECT_DIR/config/network.env"
source "$PROJECT_DIR/config/zones.env"
source "$PROJECT_DIR/.env.runtime" 2>/dev/null || true

DNS_IP="${DNS_ACTUAL_IP:-$DNS_SERVER_IP}"

# Current lesson tracker
CURRENT_LESSON=0
TOTAL_LESSONS=10
IN_SEQUENCE=false

# Check if running interactively
if [ -t 0 ]; then
    INTERACTIVE=true
else
    echo "Error: This workshop requires an interactive terminal."
    echo "Please run: ./manager.sh workshop"
    exit 1
fi

# ═══════════════════════════════════════════════════════════════════════════════
# Helper Functions
# ═══════════════════════════════════════════════════════════════════════════════

clear_screen() {
    clear 2>/dev/null || true
}

show_header() {
    echo ""
    echo -e "${CYAN}╔══════════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${NC}  ${BOLD}${YELLOW}DNS Interactive Workshop${NC}                                              ${CYAN}║${NC}"
    echo -e "${CYAN}║${NC}  ${DIM}Learn by doing - practice real DNS commands${NC}                            ${CYAN}║${NC}"
    echo -e "${CYAN}╚══════════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "  ${DIM}DNS Server: ${GREEN}${DNS_IP}${NC}  ${DIM}|  Zone: ${GREEN}${PRIMARY_ZONE}${NC}  ${DIM}|  Lesson: ${WHITE}${CURRENT_LESSON}/${TOTAL_LESSONS}${NC}"
    echo ""
}

show_lesson_title() {
    local NUM=$1
    local TITLE=$2
    CURRENT_LESSON=$NUM

    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "  ${BOOK} ${BOLD}Lesson ${NUM}: ${TITLE}${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
}

show_explanation() {
    echo -e "  ${INFO} ${BOLD}What you'll learn:${NC}"
    for line in "$@"; do
        echo -e "     ${DIM}$line${NC}"
    done
    echo ""
}

show_command() {
    local CMD=$1
    echo -e "  ${KEYBOARD} ${BOLD}Command to run:${NC}"
    echo ""
    echo -e "     ${GREEN}${CMD}${NC}"
    echo ""
}

wait_for_user() {
    local MSG="${1:-Press Enter to run the command...}"
    echo -e "  ${DIM}${MSG}${NC}"
    read -r
}

run_command() {
    local CMD=$1
    echo -e "  ${ARROW} ${DIM}Executing...${NC}"
    echo ""
    echo -e "${DIM}┌──────────────────────────────────────────────────────────────────────────────┐${NC}"

    # Run command and capture output
    OUTPUT=$(eval "$CMD" 2>&1)

    # Display output with line prefix
    echo "$OUTPUT" | while IFS= read -r line; do
        echo -e "${DIM}│${NC} $line"
    done

    echo -e "${DIM}└──────────────────────────────────────────────────────────────────────────────┘${NC}"
    echo ""
}

show_output_explanation() {
    echo -e "  ${BULB} ${BOLD}Understanding the output:${NC}"
    echo ""
    for line in "$@"; do
        echo -e "     $line"
    done
    echo ""
}

show_tip() {
    echo -e "  ${BULB} ${YELLOW}Tip:${NC} $1"
    echo ""
}

show_try_yourself() {
    local CMD=$1
    echo -e "  ${KEYBOARD} ${BOLD}Try it yourself:${NC}"
    echo -e "     ${DIM}Copy and modify this command to experiment:${NC}"
    echo ""
    echo -e "     ${CYAN}${CMD}${NC}"
    echo ""
}

next_lesson() {
    echo ""
    echo -e "  ${CHECK} ${GREEN}Lesson complete!${NC}"
    echo ""

    if [ "$IN_SEQUENCE" = "true" ] && [ "$CURRENT_LESSON" -lt "$TOTAL_LESSONS" ]; then
        echo -e "  ${DIM}[Enter] Next lesson  |  [q] Quit  |  [m] Menu${NC}"
    else
        echo -e "  ${DIM}[Enter] Return to Menu  |  [q] Quit${NC}"
    fi

    read -r -n 1 choice
    echo ""

    case $choice in
        q|Q)
            echo -e "\n  ${INFO} Thanks for learning! Run ${CYAN}./manager.sh workshop${NC} anytime to continue.\n"
            exit 0
            ;;
        m|M)
            return 1
            ;;
        *)
            return 0
            ;;
    esac
}

# ═══════════════════════════════════════════════════════════════════════════════
# Menu
# ═══════════════════════════════════════════════════════════════════════════════

show_menu() {
    clear_screen
    show_header

    echo -e "  ${BOLD}Choose a lesson:${NC}"
    echo ""
    echo -e "   ${CYAN}1${NC})  Basic DNS lookup with ${GREEN}dig${NC}"
    echo -e "   ${CYAN}2${NC})  Understanding dig output in detail"
    echo -e "   ${CYAN}3${NC})  Quick lookups with ${GREEN}dig +short${NC}"
    echo -e "   ${CYAN}4${NC})  Querying specific record types"
    echo -e "   ${CYAN}5${NC})  Reverse DNS lookups (IP → hostname)"
    echo -e "   ${CYAN}6${NC})  Using ${GREEN}nslookup${NC} command"
    echo -e "   ${CYAN}7${NC})  Using ${GREEN}host${NC} command"
    echo -e "   ${CYAN}8${NC})  Tracing DNS resolution path"
    echo -e "   ${CYAN}9${NC})  Checking DNS server status"
    echo -e "  ${CYAN}10${NC})  Viewing and understanding zone files"
    echo ""
    echo -e "   ${CYAN}a${NC})  Run all lessons from beginning"
    echo -e "   ${CYAN}q${NC})  Quit"
    echo ""
    echo -ne "  ${ARROW} Enter choice: "
    read -r choice
    case $choice in
        1) lesson_1 ;;
        2) lesson_2 ;;
        3) lesson_3 ;;
        4) lesson_4 ;;
        5) lesson_5 ;;
        6) lesson_6 ;;
        7) lesson_7 ;;
        8) lesson_8 ;;
        9) lesson_9 ;;
        10) lesson_10 ;;
        a|A) run_all_lessons ;;
        q|Q)
            echo -e "\n  ${INFO} Goodbye! Run ${CYAN}./manager.sh workshop${NC} anytime.\n"
            exit 0
            ;;
        *) ;;
    esac
}

run_all_lessons() {
    IN_SEQUENCE=true
    lesson_1 || { IN_SEQUENCE=false; return; }
    lesson_2 || { IN_SEQUENCE=false; return; }
    lesson_3 || { IN_SEQUENCE=false; return; }
    lesson_4 || { IN_SEQUENCE=false; return; }
    lesson_5 || { IN_SEQUENCE=false; return; }
    lesson_6 || { IN_SEQUENCE=false; return; }
    lesson_7 || { IN_SEQUENCE=false; return; }
    lesson_8 || { IN_SEQUENCE=false; return; }
    lesson_9 || { IN_SEQUENCE=false; return; }
    lesson_10 || { IN_SEQUENCE=false; return; }
    IN_SEQUENCE=false

    clear_screen
    show_header
    echo -e "  ${CHECK} ${GREEN}${BOLD}Congratulations! You completed all lessons!${NC}"
    echo ""
    echo -e "  You now know how to:"
    echo -e "    ${CHECK} Perform DNS lookups with dig, nslookup, and host"
    echo -e "    ${CHECK} Query specific record types (A, MX, NS, TXT, etc.)"
    echo -e "    ${CHECK} Perform reverse DNS lookups"
    echo -e "    ${CHECK} Trace the DNS resolution path"
    echo -e "    ${CHECK} Check DNS server status"
    echo -e "    ${CHECK} Read and understand zone files"
    echo ""
    echo -e "  ${BULB} ${YELLOW}Keep practicing!${NC} Try these commands on public domains too."
    echo ""
    wait_for_user "Press Enter to return to the menu..."
}

# ═══════════════════════════════════════════════════════════════════════════════
# Lesson 1: Basic DNS lookup with dig
# ═══════════════════════════════════════════════════════════════════════════════

lesson_1() {
    clear_screen
    show_header
    show_lesson_title 1 "Basic DNS lookup with dig"

    show_explanation \
        "dig (Domain Information Groper) is the most powerful DNS tool." \
        "It queries DNS servers and shows detailed information about" \
        "the response, including the actual records and metadata."

    show_command "dig @${DNS_IP} www.${PRIMARY_ZONE}"

    echo -e "  ${INFO} ${BOLD}Command breakdown:${NC}"
    echo -e "     ${YELLOW}dig${NC}        - The command itself"
    echo -e "     ${YELLOW}@${DNS_IP}${NC} - Query this specific DNS server"
    echo -e "     ${YELLOW}www.${PRIMARY_ZONE}${NC} - The hostname to look up"
    echo ""

    wait_for_user

    run_command "dig @${DNS_IP} www.${PRIMARY_ZONE}"

    show_output_explanation \
        "${CYAN}HEADER section:${NC}" \
        "  - ${YELLOW}status: NOERROR${NC} means the query succeeded" \
        "  - ${YELLOW}flags: qr aa rd ra${NC} describe server behavior" \
        "" \
        "${CYAN}QUESTION section:${NC}" \
        "  - Shows what you asked for (www.${PRIMARY_ZONE} A record)" \
        "" \
        "${CYAN}ANSWER section:${NC}" \
        "  - ${GREEN}The actual DNS record with the IP address${NC}" \
        "  - Format: NAME  TTL  CLASS  TYPE  VALUE" \
        "" \
        "${CYAN}Query time & SERVER:${NC}" \
        "  - How long the query took and which server answered"

    show_tip "The TTL (Time To Live) shows how long this answer can be cached."

    show_try_yourself "dig @${DNS_IP} mail.${PRIMARY_ZONE}"

    next_lesson
}

# ═══════════════════════════════════════════════════════════════════════════════
# Lesson 2: Understanding dig output in detail
# ═══════════════════════════════════════════════════════════════════════════════

lesson_2() {
    clear_screen
    show_header
    show_lesson_title 2 "Understanding dig output in detail"

    show_explanation \
        "Let's decode the dig response flags and sections." \
        "Understanding these helps you troubleshoot DNS issues."

    show_command "dig @${DNS_IP} ${PRIMARY_ZONE} SOA"

    echo -e "  ${INFO} ${BOLD}We're querying the SOA (Start of Authority) record${NC}"
    echo -e "     SOA contains zone metadata: admin email, serial number, timers."
    echo ""

    wait_for_user

    run_command "dig @${DNS_IP} ${PRIMARY_ZONE} SOA"

    show_output_explanation \
        "${CYAN}Flags explained:${NC}" \
        "  ${YELLOW}qr${NC} = Query Response (this is a response, not a query)" \
        "  ${YELLOW}aa${NC} = Authoritative Answer (server owns this zone)" \
        "  ${YELLOW}rd${NC} = Recursion Desired (you asked for recursion)" \
        "  ${YELLOW}ra${NC} = Recursion Available (server can do recursion)" \
        "" \
        "${CYAN}SOA Record format:${NC}" \
        "  ${YELLOW}MNAME${NC}   - Primary nameserver (ns1.${PRIMARY_ZONE})" \
        "  ${YELLOW}RNAME${NC}   - Admin email (admin.${PRIMARY_ZONE} = admin@${PRIMARY_ZONE})" \
        "  ${YELLOW}SERIAL${NC}  - Zone version (increment on changes!)" \
        "  ${YELLOW}REFRESH${NC} - How often secondaries check for updates" \
        "  ${YELLOW}RETRY${NC}   - Wait time after failed refresh" \
        "  ${YELLOW}EXPIRE${NC}  - When secondary stops answering" \
        "  ${YELLOW}MINIMUM${NC} - Negative cache TTL"

    show_tip "The SERIAL number format YYYYMMDDNN makes it easy to track changes."

    next_lesson
}

# ═══════════════════════════════════════════════════════════════════════════════
# Lesson 3: Quick lookups with dig +short
# ═══════════════════════════════════════════════════════════════════════════════

lesson_3() {
    clear_screen
    show_header
    show_lesson_title 3 "Quick lookups with dig +short"

    show_explanation \
        "Sometimes you just need the answer, not all the details." \
        "The +short option gives you only the essential information."

    show_command "dig +short @${DNS_IP} www.${PRIMARY_ZONE}"

    wait_for_user

    run_command "dig +short @${DNS_IP} www.${PRIMARY_ZONE}"

    show_output_explanation \
        "Just the IP address - clean and simple!" \
        "Perfect for scripts or quick checks."

    echo -e "  ${INFO} ${BOLD}More +short examples:${NC}"
    echo ""

    echo -e "  ${ARROW} All A records for a hostname:"
    run_command "dig +short @${DNS_IP} ns1.${PRIMARY_ZONE}"

    echo -e "  ${ARROW} MX records (mail servers):"
    run_command "dig +short @${DNS_IP} ${PRIMARY_ZONE} MX"

    echo -e "  ${ARROW} TXT records:"
    run_command "dig +short @${DNS_IP} ${PRIMARY_ZONE} TXT"

    show_tip "Use +short in scripts: IP=\$(dig +short @server hostname)"

    next_lesson
}

# ═══════════════════════════════════════════════════════════════════════════════
# Lesson 4: Querying specific record types
# ═══════════════════════════════════════════════════════════════════════════════

lesson_4() {
    clear_screen
    show_header
    show_lesson_title 4 "Querying specific record types"

    show_explanation \
        "DNS has many record types. You can query any type by name." \
        "Common types: A, AAAA, MX, NS, TXT, CNAME, PTR, SOA"

    echo -e "  ${INFO} ${BOLD}Let's explore different record types:${NC}"
    echo ""

    # A Record
    echo -e "  ${BOOK} ${CYAN}A Record${NC} - Maps hostname to IPv4 address"
    show_command "dig +short @${DNS_IP} www.${PRIMARY_ZONE} A"
    wait_for_user "Press Enter to query A record..."
    run_command "dig +short @${DNS_IP} www.${PRIMARY_ZONE} A"

    # NS Record
    echo -e "  ${BOOK} ${CYAN}NS Record${NC} - Name servers for the zone"
    show_command "dig +short @${DNS_IP} ${PRIMARY_ZONE} NS"
    wait_for_user "Press Enter to query NS record..."
    run_command "dig +short @${DNS_IP} ${PRIMARY_ZONE} NS"

    # MX Record
    echo -e "  ${BOOK} ${CYAN}MX Record${NC} - Mail servers (with priority)"
    show_command "dig +short @${DNS_IP} ${PRIMARY_ZONE} MX"
    wait_for_user "Press Enter to query MX record..."
    run_command "dig +short @${DNS_IP} ${PRIMARY_ZONE} MX"

    show_output_explanation \
        "MX output format: ${YELLOW}PRIORITY MAILSERVER${NC}" \
        "Lower priority number = higher preference" \
        "Email for ${PRIMARY_ZONE} goes to the server with lowest number"

    # CNAME Record
    echo -e "  ${BOOK} ${CYAN}CNAME Record${NC} - Alias pointing to another name"
    show_command "dig +short @${DNS_IP} webmail.${PRIMARY_ZONE} CNAME"
    wait_for_user "Press Enter to query CNAME record..."
    run_command "dig +short @${DNS_IP} webmail.${PRIMARY_ZONE} CNAME"

    show_tip "Query ANY to get all record types: dig @server domain ANY"

    next_lesson
}

# ═══════════════════════════════════════════════════════════════════════════════
# Lesson 5: Reverse DNS lookups
# ═══════════════════════════════════════════════════════════════════════════════

lesson_5() {
    clear_screen
    show_header
    show_lesson_title 5 "Reverse DNS lookups (IP → hostname)"

    show_explanation \
        "Forward DNS: hostname → IP address" \
        "Reverse DNS: IP address → hostname" \
        "" \
        "Reverse DNS is used for:" \
        "  - Email server verification (anti-spam)" \
        "  - Security logging" \
        "  - Network troubleshooting"

    show_command "dig @${DNS_IP} -x ${WEB_SERVER_IP}"

    echo -e "  ${INFO} ${BOLD}The -x flag triggers a reverse lookup${NC}"
    echo -e "     dig automatically converts ${WEB_SERVER_IP} to"
    echo -e "     ${CYAN}30.27.4.10.in-addr.arpa${NC} and queries for PTR record"
    echo ""

    wait_for_user

    run_command "dig @${DNS_IP} -x ${WEB_SERVER_IP}"

    show_output_explanation \
        "The ${YELLOW}PTR record${NC} in the ANSWER section shows the hostname." \
        "" \
        "How reverse zones work:" \
        "  1. Take IP: ${GREEN}10.4.27.30${NC}" \
        "  2. Reverse octets: ${CYAN}30.27.4.10${NC}" \
        "  3. Add suffix: ${CYAN}30.27.4.10.in-addr.arpa${NC}" \
        "  4. Query for PTR record"

    echo -e "  ${ARROW} Short version:"
    run_command "dig +short @${DNS_IP} -x ${WEB_SERVER_IP}"

    show_tip "Many email servers reject mail if sender IP has no reverse DNS!"

    next_lesson
}

# ═══════════════════════════════════════════════════════════════════════════════
# Lesson 6: Using nslookup
# ═══════════════════════════════════════════════════════════════════════════════

lesson_6() {
    clear_screen
    show_header
    show_lesson_title 6 "Using nslookup command"

    show_explanation \
        "nslookup is an older but still useful DNS tool." \
        "It's available on Windows, Mac, and Linux." \
        "Simpler output than dig, good for quick checks."

    show_command "nslookup www.${PRIMARY_ZONE} ${DNS_IP}"

    echo -e "  ${INFO} ${BOLD}Syntax: nslookup HOSTNAME SERVER${NC}"
    echo ""

    wait_for_user

    run_command "nslookup www.${PRIMARY_ZONE} ${DNS_IP}"

    show_output_explanation \
        "${CYAN}Server:${NC} - The DNS server that answered" \
        "${CYAN}Address:${NC} - DNS server's IP and port (53)" \
        "" \
        "${CYAN}Name:${NC} - The hostname you queried" \
        "${CYAN}Address:${NC} - The resolved IP address"

    echo -e "  ${ARROW} Reverse lookup with nslookup:"
    run_command "nslookup ${WEB_SERVER_IP} ${DNS_IP}"

    show_tip "nslookup also has an interactive mode - just type 'nslookup' alone"

    next_lesson
}

# ═══════════════════════════════════════════════════════════════════════════════
# Lesson 7: Using host command
# ═══════════════════════════════════════════════════════════════════════════════

lesson_7() {
    clear_screen
    show_header
    show_lesson_title 7 "Using host command"

    show_explanation \
        "host is the simplest DNS lookup tool." \
        "Clean, readable output - perfect for quick queries."

    show_command "host www.${PRIMARY_ZONE} ${DNS_IP}"

    wait_for_user

    run_command "host www.${PRIMARY_ZONE} ${DNS_IP}"

    show_output_explanation \
        "Simple one-line answer showing the IP address." \
        "Great for scripts and quick checks."

    echo -e "  ${ARROW} Query MX records:"
    run_command "host -t MX ${PRIMARY_ZONE} ${DNS_IP}"

    echo -e "  ${ARROW} Query NS records:"
    run_command "host -t NS ${PRIMARY_ZONE} ${DNS_IP}"

    echo -e "  ${ARROW} Reverse lookup:"
    run_command "host ${WEB_SERVER_IP} ${DNS_IP}"

    echo -e "  ${ARROW} Verbose output (-v):"
    show_command "host -v www.${PRIMARY_ZONE} ${DNS_IP}"
    wait_for_user "Press Enter to see verbose output..."
    run_command "host -v www.${PRIMARY_ZONE} ${DNS_IP}"

    show_tip "Use -a flag to query all record types: host -a domain server"

    next_lesson
}

# ═══════════════════════════════════════════════════════════════════════════════
# Lesson 8: Tracing DNS resolution path
# ═══════════════════════════════════════════════════════════════════════════════

lesson_8() {
    clear_screen
    show_header
    show_lesson_title 8 "Tracing DNS resolution path"

    show_explanation \
        "DNS resolution involves multiple servers:" \
        "  Root → TLD → Authoritative" \
        "" \
        "The +trace option shows each step of this journey." \
        "Useful for understanding DNS hierarchy and debugging."

    show_command "dig +trace @${DNS_IP} www.${PRIMARY_ZONE}"

    echo -e "  ${INFO} ${BOLD}This shows the full resolution path${NC}"
    echo -e "     Note: For local zones, the trace is short!"
    echo ""

    wait_for_user

    run_command "dig +trace @${DNS_IP} www.${PRIMARY_ZONE} 2>&1 | head -40"

    show_output_explanation \
        "For a ${YELLOW}local zone${NC} like ${PRIMARY_ZONE}, our server answers directly." \
        "" \
        "For an ${YELLOW}external domain${NC}, you'd see:" \
        "  1. Query to root servers (.)" \
        "  2. Referral to TLD servers (.com, .org, etc.)" \
        "  3. Referral to authoritative servers" \
        "  4. Final answer"

    echo -e "  ${ARROW} Try tracing an external domain:"
    show_command "dig +trace google.com"
    echo -e "     ${DIM}(This queries public DNS servers, not our lab server)${NC}"
    echo ""

    show_tip "Use +trace to debug DNS delegation issues"

    next_lesson
}

# ═══════════════════════════════════════════════════════════════════════════════
# Lesson 9: Checking DNS server status
# ═══════════════════════════════════════════════════════════════════════════════

lesson_9() {
    clear_screen
    show_header
    show_lesson_title 9 "Checking DNS server status"

    show_explanation \
        "System administrators need to monitor DNS servers." \
        "Let's learn commands to check if BIND9 is working."

    echo -e "  ${BOOK} ${CYAN}Check if BIND9 service is running:${NC}"
    show_command "multipass exec dns-primary -- systemctl status named"
    wait_for_user
    run_command "multipass exec dns-primary -- systemctl status named 2>&1 | head -15"

    echo -e "  ${BOOK} ${CYAN}View BIND9 logs (recent entries):${NC}"
    show_command "multipass exec dns-primary -- journalctl -u named -n 10"
    wait_for_user
    run_command "multipass exec dns-primary -- journalctl -u named -n 10 --no-pager 2>&1"

    echo -e "  ${BOOK} ${CYAN}Check DNS server version:${NC}"
    show_command "dig @${DNS_IP} version.bind txt chaos"
    wait_for_user
    run_command "dig +short @${DNS_IP} version.bind txt chaos 2>&1 || echo 'Version hidden (good security practice!)'"

    show_output_explanation \
        "${CYAN}systemctl status${NC} - Shows if service is active and recent logs" \
        "${CYAN}journalctl${NC} - Shows detailed service logs" \
        "${CYAN}version.bind${NC} - Special query to get BIND version"

    show_tip "In production, hide the version with 'version none;' in named.conf"

    next_lesson
}

# ═══════════════════════════════════════════════════════════════════════════════
# Lesson 10: Viewing zone files
# ═══════════════════════════════════════════════════════════════════════════════

lesson_10() {
    clear_screen
    show_header
    show_lesson_title 10 "Viewing and understanding zone files"

    show_explanation \
        "Zone files contain the actual DNS records." \
        "Understanding their format is key to managing DNS."

    echo -e "  ${BOOK} ${CYAN}Forward zone file (hostname → IP):${NC}"
    show_command "multipass exec dns-primary -- cat /etc/bind/zones/db.${PRIMARY_ZONE}"
    wait_for_user
    run_command "multipass exec dns-primary -- cat /etc/bind/zones/db.${PRIMARY_ZONE} 2>&1 | head -40"

    show_output_explanation \
        "${CYAN}Zone file syntax:${NC}" \
        "  ${YELLOW}\$TTL${NC}     - Default Time To Live for records" \
        "  ${YELLOW}@${NC}        - Shorthand for zone name (${PRIMARY_ZONE})" \
        "  ${YELLOW}IN${NC}       - Internet class (always use this)" \
        "  ${YELLOW}SOA${NC}      - Start of Authority (zone metadata)" \
        "  ${YELLOW}NS${NC}       - Name Server record" \
        "  ${YELLOW}A${NC}        - IPv4 address record" \
        "  ${YELLOW}CNAME${NC}    - Canonical name (alias)" \
        "  ${YELLOW}MX${NC}       - Mail exchanger" \
        "" \
        "${CYAN}Important:${NC} Names ending with . are absolute (FQDN)" \
        "          Names without . are relative to the zone"

    wait_for_user "Press Enter to see the reverse zone..."

    echo -e "  ${BOOK} ${CYAN}Reverse zone file (IP → hostname):${NC}"
    run_command "multipass exec dns-primary -- cat /etc/bind/zones/db.27.4.10 2>&1"

    show_output_explanation \
        "${CYAN}Reverse zone:${NC}" \
        "  ${YELLOW}PTR${NC} records map IPs back to hostnames" \
        "  Only the last octet is used (relative to zone)" \
        "  Zone name: 27.4.10.in-addr.arpa (network reversed)"

    show_tip "Always increment the SERIAL number when editing zone files!"

    next_lesson
}

# ═══════════════════════════════════════════════════════════════════════════════
# Main
# ═══════════════════════════════════════════════════════════════════════════════

# Check if DNS server is running
if ! multipass info dns-primary &>/dev/null 2>&1; then
    echo -e "${RED}Error: DNS server VM not found.${NC}"
    echo -e "Run ${CYAN}./manager.sh setup${NC} first to create the lab."
    exit 1
fi

# Start with menu
while true; do
    show_menu
done
