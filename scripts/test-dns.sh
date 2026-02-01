#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════════
# DNS Server Lab - Test Suite
# ═══════════════════════════════════════════════════════════════════════════════

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
DIM='\033[2m'
BOLD='\033[1m'
NC='\033[0m'

CHECK="${GREEN}✓${NC}"
CROSS="${RED}✗${NC}"
INFO="${BLUE}ℹ${NC}"

# Load configuration
source "$PROJECT_DIR/config/network.env"
source "$PROJECT_DIR/config/zones.env"
source "$PROJECT_DIR/.env.runtime" 2>/dev/null || true

DNS_IP="${DNS_ACTUAL_IP:-$DNS_SERVER_IP}"

PASSED=0
FAILED=0

run_test() {
    local TEST_NAME="$1"
    local QUERY="$2"
    local EXPECTED_PATTERN="$3"

    echo -ne "  Testing ${TEST_NAME}... "

    RESULT=$(multipass exec "$DNS_SERVER_NAME" -- dig +short @localhost $QUERY 2>/dev/null || echo "")

    if [ -n "$RESULT" ] && echo "$RESULT" | grep -qE "$EXPECTED_PATTERN"; then
        echo -e "${CHECK} ${GREEN}PASS${NC}"
        echo -e "    ${DIM}→ $RESULT${NC}"
        PASSED=$((PASSED + 1))
    else
        echo -e "${CROSS} ${RED}FAIL${NC}"
        echo -e "    ${DIM}Expected pattern: $EXPECTED_PATTERN${NC}"
        echo -e "    ${DIM}Got: ${RESULT:-nothing}${NC}"
        FAILED=$((FAILED + 1))
    fi
}

echo ""
echo -e "${BOLD}${CYAN}DNS Test Suite${NC}"
echo -e "${DIM}Testing DNS server at ${DNS_IP}${NC}"
echo ""
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# A Records
echo -e "${BOLD}A Records (hostname → IPv4):${NC}"
run_test "www.${PRIMARY_ZONE}" "www.${PRIMARY_ZONE}" "^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$"
run_test "ns1.${PRIMARY_ZONE}" "ns1.${PRIMARY_ZONE}" "^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$"
run_test "mail.${PRIMARY_ZONE}" "mail.${PRIMARY_ZONE}" "^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$"
echo ""

# CNAME Records
echo -e "${BOLD}CNAME Records (aliases):${NC}"
run_test "webmail.${PRIMARY_ZONE}" "webmail.${PRIMARY_ZONE} CNAME" "www\.${PRIMARY_ZONE}"
run_test "files.${PRIMARY_ZONE}" "files.${PRIMARY_ZONE} CNAME" "ftp\.${PRIMARY_ZONE}"
echo ""

# MX Records
echo -e "${BOLD}MX Records (mail servers):${NC}"
run_test "${PRIMARY_ZONE} MX" "${PRIMARY_ZONE} MX" "mail\.${PRIMARY_ZONE}"
echo ""

# NS Records
echo -e "${BOLD}NS Records (name servers):${NC}"
run_test "${PRIMARY_ZONE} NS" "${PRIMARY_ZONE} NS" "ns1\.${PRIMARY_ZONE}"
echo ""

# TXT Records
echo -e "${BOLD}TXT Records:${NC}"
run_test "${PRIMARY_ZONE} TXT (SPF)" "${PRIMARY_ZONE} TXT" "spf1"
echo ""

# PTR Records (Reverse DNS)
echo -e "${BOLD}PTR Records (reverse DNS):${NC}"
run_test "Reverse ${WEB_SERVER_IP}" "-x ${WEB_SERVER_IP}" "www\.${PRIMARY_ZONE}"
echo ""

# Forwarders
echo -e "${BOLD}External Resolution (forwarders):${NC}"
run_test "google.com (external)" "google.com" "^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$"
echo ""

echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo -e "${BOLD}Results:${NC} ${GREEN}${PASSED} passed${NC}, ${RED}${FAILED} failed${NC}"
echo ""

if [ $FAILED -eq 0 ]; then
    echo -e "${CHECK} ${GREEN}All tests passed!${NC}"
    exit 0
else
    echo -e "${CROSS} ${RED}Some tests failed${NC}"
    exit 1
fi
