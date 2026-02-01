#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════════
# DNS Server Lab - Interactive Demo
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
DIM='\033[2m'
BOLD='\033[1m'
NC='\033[0m'

ARROW="${CYAN}→${NC}"
INFO="${BLUE}ℹ${NC}"
BOOK="${MAGENTA}📖${NC}"

# Load configuration
source "$PROJECT_DIR/config/network.env"
source "$PROJECT_DIR/config/zones.env"
source "$PROJECT_DIR/.env.runtime" 2>/dev/null || true

DNS_IP="${DNS_ACTUAL_IP:-$DNS_SERVER_IP}"

pause() {
    echo ""
    read -p "$(echo -e "${DIM}Press Enter to continue...${NC}")" </dev/tty
}

demo_query() {
    local TITLE="$1"
    local DESC="$2"
    local CMD="$3"

    echo ""
    echo -e "${BOLD}${CYAN}═══════════════════════════════════════════════════════════════════════${NC}"
    echo -e "${BOLD}${TITLE}${NC}"
    echo -e "${DIM}${DESC}${NC}"
    echo -e "${BOLD}${CYAN}═══════════════════════════════════════════════════════════════════════${NC}"
    echo ""
    echo -e "${ARROW} Command: ${YELLOW}${CMD}${NC}"
    echo ""
    echo -e "${DIM}Output:${NC}"
    echo ""

    eval "$CMD" 2>/dev/null || echo -e "${RED}Query failed${NC}"

    pause
}

echo ""
echo -e "${CYAN}╔════════════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║${NC}                                                                        ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}   ${BOLD}${YELLOW}DNS Query Demo${NC}                                                      ${CYAN} ║${NC}"
echo -e "${CYAN}║${NC}   ${DIM}Interactive walkthrough of DNS queries${NC}                              ${CYAN} ║${NC}"
echo -e "${CYAN}║${NC}                                                                        ${CYAN}║${NC}"
echo -e "${CYAN}╚════════════════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${INFO} This demo will show various DNS query types and explain the output."
echo -e "${INFO} DNS Server: ${CYAN}${DNS_IP}${NC}"

pause

# Demo 1: Basic A Record Query
demo_query \
    "1. Basic A Record Query" \
    "Looking up the IP address of www.${PRIMARY_ZONE}" \
    "multipass exec $DNS_SERVER_NAME -- dig @localhost www.${PRIMARY_ZONE}"

# Demo 2: Short Output
demo_query \
    "2. Short Output (+short)" \
    "Get just the answer, no extra information" \
    "multipass exec $DNS_SERVER_NAME -- dig +short @localhost www.${PRIMARY_ZONE}"

# Demo 3: Reverse DNS
demo_query \
    "3. Reverse DNS Lookup (-x)" \
    "Finding the hostname for IP ${WEB_SERVER_IP}" \
    "multipass exec $DNS_SERVER_NAME -- dig @localhost -x ${WEB_SERVER_IP}"

# Demo 4: MX Record
demo_query \
    "4. MX Record Query" \
    "Finding mail servers for ${PRIMARY_ZONE}" \
    "multipass exec $DNS_SERVER_NAME -- dig @localhost ${PRIMARY_ZONE} MX"

# Demo 5: NS Record
demo_query \
    "5. NS Record Query" \
    "Finding authoritative name servers for ${PRIMARY_ZONE}" \
    "multipass exec $DNS_SERVER_NAME -- dig @localhost ${PRIMARY_ZONE} NS"

# Demo 6: SOA Record
demo_query \
    "6. SOA Record Query" \
    "Getting zone metadata (serial, timers, admin)" \
    "multipass exec $DNS_SERVER_NAME -- dig @localhost ${PRIMARY_ZONE} SOA"

# Demo 7: TXT Record
demo_query \
    "7. TXT Record Query" \
    "Getting text records (SPF, verification, etc.)" \
    "multipass exec $DNS_SERVER_NAME -- dig @localhost ${PRIMARY_ZONE} TXT"

# Demo 8: CNAME Record
demo_query \
    "8. CNAME Record Query" \
    "Finding the canonical name for an alias" \
    "multipass exec $DNS_SERVER_NAME -- dig @localhost webmail.${PRIMARY_ZONE}"

# Demo 9: ANY Query
demo_query \
    "9. ANY Query (All Records)" \
    "Getting all records for a hostname" \
    "multipass exec $DNS_SERVER_NAME -- dig @localhost ${PRIMARY_ZONE} ANY"

# Demo 10: Trace
demo_query \
    "10. Trace Query (+trace)" \
    "Following the full DNS resolution path" \
    "multipass exec $DNS_SERVER_NAME -- dig +trace @localhost www.${PRIMARY_ZONE} 2>&1 | head -40"

echo ""
echo -e "${GREEN}╔════════════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║${NC}                                                                        ${GREEN}║${NC}"
echo -e "${GREEN}║${NC}   ${BOLD}Demo Complete!${NC}                                                       ${GREEN}║${NC}"
echo -e "${GREEN}║${NC}                                                                        ${GREEN}║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${BOOK} ${BOLD}Quick Reference:${NC}"
echo ""
echo -e "  ${YELLOW}dig domain${NC}              Basic query"
echo -e "  ${YELLOW}dig domain TYPE${NC}         Query specific record type (A, MX, NS, etc.)"
echo -e "  ${YELLOW}dig @server domain${NC}      Query specific DNS server"
echo -e "  ${YELLOW}dig +short domain${NC}       Short output (just the answer)"
echo -e "  ${YELLOW}dig -x IP${NC}               Reverse DNS lookup"
echo -e "  ${YELLOW}dig +trace domain${NC}       Trace full resolution path"
echo ""
