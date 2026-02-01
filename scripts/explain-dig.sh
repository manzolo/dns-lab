#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════════
# DNS Server Lab - Explained dig Query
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

QUERY="$1"

if [ -z "$QUERY" ]; then
    echo -e "${RED}Usage: ./manager.sh dig <hostname>${NC}"
    exit 1
fi

# Add domain if not fully qualified
if [[ ! "$QUERY" == *.* ]]; then
    QUERY="${QUERY}.${PRIMARY_ZONE}"
fi

echo ""
echo -e "${CYAN}╔════════════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║${NC} ${BOLD}Explained DNS Query${NC}                                                    ${CYAN}║${NC}"
echo -e "${CYAN}╚════════════════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${ARROW} Query: ${YELLOW}${QUERY}${NC}"
echo -e "${ARROW} Server: ${YELLOW}${DNS_IP}${NC}"
echo ""

# Run the query
echo -e "${BOLD}${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BOLD}Full dig output:${NC}"
echo -e "${BOLD}${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

OUTPUT=$(multipass exec "$DNS_SERVER_NAME" -- dig @localhost "$QUERY" 2>/dev/null)
echo "$OUTPUT"

echo ""
echo -e "${BOLD}${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BOOK} ${BOLD}Output Explained:${NC}"
echo -e "${BOLD}${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# Header section
echo -e "${BOLD}HEADER Section:${NC}"
echo -e "  ${DIM}Shows query details and response status${NC}"
echo ""

# Extract and explain status
STATUS=$(echo "$OUTPUT" | grep "status:" | sed 's/.*status: \([^,]*\).*/\1/')
echo -e "  ${ARROW} Status: ${GREEN}${STATUS}${NC}"
if [ "$STATUS" = "NOERROR" ]; then
    echo -e "    ${DIM}Query successful, record found${NC}"
elif [ "$STATUS" = "NXDOMAIN" ]; then
    echo -e "    ${DIM}Domain does not exist${NC}"
elif [ "$STATUS" = "SERVFAIL" ]; then
    echo -e "    ${DIM}Server failed to process query${NC}"
fi
echo ""

# Extract flags
FLAGS=$(echo "$OUTPUT" | grep "flags:" | sed 's/.*flags: \([^;]*\).*/\1/')
echo -e "  ${ARROW} Flags: ${GREEN}${FLAGS}${NC}"
echo -e "    ${DIM}qr = Query Response (this is a response)${NC}"
echo -e "    ${DIM}aa = Authoritative Answer (server is authoritative)${NC}"
echo -e "    ${DIM}rd = Recursion Desired (client requested recursion)${NC}"
echo -e "    ${DIM}ra = Recursion Available (server supports recursion)${NC}"
echo ""

# Answer section
echo -e "${BOLD}ANSWER Section:${NC}"
echo -e "  ${DIM}Contains the actual DNS records that answer the query${NC}"
echo ""

ANSWER=$(echo "$OUTPUT" | sed -n '/;; ANSWER SECTION:/,/^$/p' | grep -v "^;")
if [ -n "$ANSWER" ]; then
    while IFS= read -r line; do
        if [ -n "$line" ]; then
            echo -e "  ${GREEN}$line${NC}"

            # Parse and explain
            NAME=$(echo "$line" | awk '{print $1}')
            TTL=$(echo "$line" | awk '{print $2}')
            TYPE=$(echo "$line" | awk '{print $4}')
            VALUE=$(echo "$line" | awk '{print $5}')

            echo -e "    ${DIM}├── Name: $NAME (the queried hostname)${NC}"
            echo -e "    ${DIM}├── TTL: $TTL seconds (cache time)${NC}"
            echo -e "    ${DIM}├── Type: $TYPE (record type)${NC}"
            echo -e "    ${DIM}└── Value: $VALUE (the answer)${NC}"
            echo ""
        fi
    done <<< "$ANSWER"
else
    echo -e "  ${DIM}No records found in answer section${NC}"
fi
echo ""

# Query time
QUERY_TIME=$(echo "$OUTPUT" | grep "Query time:" | sed 's/.*Query time: //')
echo -e "${BOLD}Performance:${NC}"
echo -e "  ${ARROW} Query time: ${GREEN}${QUERY_TIME}${NC}"
echo ""

# Server info
SERVER=$(echo "$OUTPUT" | grep "SERVER:" | sed 's/.*SERVER: //')
echo -e "${BOLD}Server:${NC}"
echo -e "  ${ARROW} Responded by: ${GREEN}${SERVER}${NC}"
echo ""
