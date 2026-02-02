#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════════
# DNS Server Lab - Main Setup Script
# ═══════════════════════════════════════════════════════════════════════════════
# This script orchestrates the complete DNS lab setup with educational output.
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
MAGENTA='\033[0;35m'
DIM='\033[2m'
BOLD='\033[1m'
NC='\033[0m'

# Symbols
CHECK="${GREEN}✓${NC}"
ARROW="${CYAN}→${NC}"
CROSS="${RED}✗${NC}"
WARN="${YELLOW}⚠${NC}"
INFO="${BLUE}ℹ${NC}"
BOOK="${MAGENTA}📖${NC}"

# Load configuration
source "$PROJECT_DIR/config/network.env"
source "$PROJECT_DIR/config/zones.env"

# Track start time
START_TIME=$(date +%s)

show_step() {
    local STEP_NUM=$1
    local TOTAL_STEPS=$2
    local STEP_TITLE=$3
    local STEP_DESC=$4

    echo ""
    echo -e "${BOLD}${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${ARROW} ${BOLD}[${STEP_NUM}/${TOTAL_STEPS}]${NC} ${BOLD}${STEP_TITLE}${NC}"
    echo -e "${DIM}   ${STEP_DESC}${NC}"
    echo -e "${BOLD}${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
}

show_theory() {
    local TITLE=$1
    shift
    echo ""
    echo -e "  ${BOOK} ${BOLD}${MAGENTA}$TITLE${NC}"
    echo ""
    for line in "$@"; do
        echo -e "     ${DIM}$line${NC}"
    done
    echo ""
}

step() {
    echo -e "  ${ARROW} $1"
}

step_done() {
    echo -e "  ${CHECK} $1"
}

step_info() {
    echo -e "  ${INFO} ${DIM}$1${NC}"
}

step_warn() {
    echo -e "  ${WARN} ${YELLOW}$1${NC}"
}

# ═══════════════════════════════════════════════════════════════════════════════
# INTRO
# ═══════════════════════════════════════════════════════════════════════════════

echo ""
echo -e "${CYAN}╔════════════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║${NC}                                                                        ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}   ${BOLD}${YELLOW}DNS Server Lab - Full Setup${NC}                                         ${CYAN} ║${NC}"
echo -e "${CYAN}║${NC}                                                                        ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}   ${DIM}Building a complete DNS infrastructure with BIND9${NC}                   ${CYAN} ║${NC}"
echo -e "${CYAN}║${NC}   ${DIM}Every step explains what's happening and why${NC}                        ${CYAN} ║${NC}"
echo -e "${CYAN}║${NC}                                                                        ${CYAN}║${NC}"
echo -e "${CYAN}╚════════════════════════════════════════════════════════════════════════╝${NC}"
echo ""

echo -e "${BOLD}What we'll build:${NC}"
echo -e "  ${ARROW} DNS Server (${CYAN}dns-primary${NC}) at ${GREEN}${DNS_SERVER_IP}${NC}"
echo -e "  ${ARROW} Forward zone: ${CYAN}${PRIMARY_ZONE}${NC}"
echo -e "  ${ARROW} Reverse zone: ${CYAN}${REVERSE_ZONE}${NC}"
echo -e "  ${ARROW} Client VM for testing"
echo ""

sleep 2

# ═══════════════════════════════════════════════════════════════════════════════
# STEP 1: Prerequisites
# ═══════════════════════════════════════════════════════════════════════════════

show_step 1 5 "Checking Prerequisites" "Verifying multipass, network connectivity, and system resources"

"$SCRIPT_DIR/01-check-prerequisites.sh"

# ═══════════════════════════════════════════════════════════════════════════════
# STEP 2: Create DNS Server VM
# ═══════════════════════════════════════════════════════════════════════════════

show_step 2 5 "Creating DNS Server VM" "Launching Ubuntu VM with multipass for the BIND9 server"

show_theory "What is a DNS Server?" \
    "A DNS server is a computer that answers DNS queries." \
    "It translates human-readable domain names (like www.google.com)" \
    "into IP addresses (like 142.250.180.68) that computers use." \
    "" \
    "We're using BIND9 (Berkeley Internet Name Domain), the most" \
    "widely used DNS software on the internet."

"$SCRIPT_DIR/02-create-dns-vm.sh"

# ═══════════════════════════════════════════════════════════════════════════════
# STEP 3: Install and Configure BIND9
# ═══════════════════════════════════════════════════════════════════════════════

show_step 3 5 "Installing and Configuring BIND9" "Setting up the DNS server software with our zones"

show_theory "BIND9 Configuration Files" \
    "BIND9 uses several configuration files:" \
    "" \
    "• named.conf.options - Server settings (forwarders, recursion)" \
    "• named.conf.local   - Zone definitions (which domains we manage)" \
    "• Zone files         - Actual DNS records (A, MX, CNAME, etc.)" \
    "" \
    "We'll configure each of these step by step."

"$SCRIPT_DIR/03-configure-bind9.sh"

# ═══════════════════════════════════════════════════════════════════════════════
# STEP 4: Create Zone Files
# ═══════════════════════════════════════════════════════════════════════════════

show_step 4 5 "Creating Zone Files" "Writing forward and reverse zone files with DNS records"

show_theory "Forward vs Reverse Zones" \
    "Forward Zone (${PRIMARY_ZONE}):" \
    "  Translates hostnames → IP addresses" \
    "  Example: www.lab.local → 10.4.27.30" \
    "" \
    "Reverse Zone (${REVERSE_ZONE}):" \
    "  Translates IP addresses → hostnames" \
    "  Example: 10.4.27.30 → www.lab.local" \
    "" \
    "Reverse DNS is important for email servers, logging, and security."

"$SCRIPT_DIR/04-create-zones.sh"

# ═══════════════════════════════════════════════════════════════════════════════
# STEP 5: Create Client VM and Test
# ═══════════════════════════════════════════════════════════════════════════════

show_step 5 5 "Creating Client VM and Testing" "Setting up a client to test DNS resolution"

show_theory "Testing DNS" \
    "We'll use these tools to verify our DNS server works:" \
    "" \
    "• dig    - Detailed DNS queries with full response" \
    "• host   - Simple hostname lookups" \
    "• nslookup - Interactive DNS queries" \
    "" \
    "A working DNS should resolve both forward (name→IP)" \
    "and reverse (IP→name) queries."

"$SCRIPT_DIR/05-create-client-test.sh"

# ═══════════════════════════════════════════════════════════════════════════════
# COMPLETION
# ═══════════════════════════════════════════════════════════════════════════════

END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))
MINUTES=$((DURATION / 60))
SECONDS=$((DURATION % 60))

echo ""
echo -e "${GREEN}╔════════════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║${NC}                                                                        ${GREEN}║${NC}"
echo -e "${GREEN}║${NC}   ${CHECK} ${BOLD}DNS Server Lab is Ready!${NC}                                          ${GREEN} ║${NC}"
echo -e "${GREEN}║${NC}                                                                        ${GREEN}║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "   Setup completed in ${BOLD}${MINUTES}m ${SECONDS}s${NC}"
echo ""
echo -e "${BOLD}   DNS Server:${NC}"
echo -e "   ├── IP:       ${CYAN}${DNS_SERVER_IP}${NC}"
echo -e "   ├── Hostname: ${CYAN}${DNS_SERVER_HOSTNAME}${NC}"
echo -e "   └── Zone:     ${CYAN}${PRIMARY_ZONE}${NC}"
echo ""
echo -e "${BOLD}   Quick Test Commands:${NC}"
echo -e "   ${DIM}dig @${DNS_SERVER_IP} www.${PRIMARY_ZONE}${NC}"
echo -e "   ${DIM}dig @${DNS_SERVER_IP} -x ${WEB_SERVER_IP}${NC}"
echo ""
echo -e "${BOLD}   Lab Commands:${NC}"
echo -e "   ${DIM}./manager.sh test${NC}     - Run all DNS tests"
echo -e "   ${DIM}./manager.sh demo${NC}     - Interactive DNS demo"
echo -e "   ${DIM}./manager.sh workshop${NC} - Interactive hands-on learning"
echo ""
echo -e "${BOLD}   💻 Explore the VMs:${NC}"
echo -e "   ${DIM}multipass shell dns-primary${NC} - Access DNS server (with helpful commands)"
echo -e "   ${DIM}multipass shell client1${NC}     - Access client (with dig examples)"
echo ""
echo -e "   ${INFO} ${DIM}Each VM shows a welcome message with useful commands and examples!${NC}"
echo ""
