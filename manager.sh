#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════════
# DNS Server Lab - Manager CLI
# ═══════════════════════════════════════════════════════════════════════════════
#
# An educational lab to learn how to configure a DNS server from scratch.
# Every step of the build explains what it's doing and why.
#
# Author: Generated with Claude
# License: MIT
#
# ═══════════════════════════════════════════════════════════════════════════════

set -e

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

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
source "$SCRIPT_DIR/config/network.env" 2>/dev/null || true
source "$SCRIPT_DIR/config/zones.env" 2>/dev/null || true

show_banner() {
    echo ""
    echo -e "${CYAN}╔════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${NC}                                                                        ${CYAN}║${NC}"
    echo -e "${CYAN}║${NC}   ${BOLD}${YELLOW}DNS Server Lab${NC}                                                      ${CYAN} ║${NC}"
    echo -e "${CYAN}║${NC}   ${DIM}Learn to configure a DNS server step by step${NC}                       ${CYAN}  ║${NC}"
    echo -e "${CYAN}║${NC}                                                                        ${CYAN}║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
}

show_help() {
    show_banner
    echo -e "${BOLD}Usage:${NC} ./manager.sh <command>"
    echo ""
    echo -e "${BOLD}Available commands:${NC}"
    echo ""
    echo -e "  ${GREEN}setup${NC}        Install the complete DNS lab (with explanations)"
    echo -e "  ${GREEN}theory${NC}       Show DNS theory only (no installation)"
    echo -e "  ${GREEN}workshop${NC}     Interactive hands-on learning lab"
    echo -e "  ${GREEN}status${NC}       Show VM and service status"
    echo -e "  ${GREEN}info${NC}         Show access information and configuration"
    echo -e "  ${GREEN}test${NC}         Run DNS functionality tests"
    echo -e "  ${GREEN}demo${NC}         Run an interactive DNS query demo"
    echo ""
    echo -e "  ${YELLOW}shell${NC} <vm>   Open a shell in the specified VM"
    echo -e "  ${YELLOW}logs${NC}  <vm>   Show DNS server logs"
    echo -e "  ${YELLOW}dig${NC}   <name> Execute a DNS query with explanation"
    echo ""
    echo -e "  ${RED}destroy${NC}      Delete all lab VMs"
    echo ""
    echo -e "${BOLD}Examples:${NC}"
    echo -e "  ${DIM}./manager.sh setup${NC}        # Install with step-by-step explanations"
    echo -e "  ${DIM}./manager.sh theory${NC}       # Theory only, no installation"
    echo -e "  ${DIM}./manager.sh dig www${NC}      # Explained DNS query"
    echo ""
}

cmd_setup() {
    show_banner
    echo -e "${INFO} Starting complete DNS lab setup..."
    echo -e "${DIM}   VMs will be created with Multipass and BIND9 configured${NC}"
    echo ""

    "$SCRIPT_DIR/scripts/setup-all.sh"
}

cmd_theory() {
    show_banner
    "$SCRIPT_DIR/scripts/00-theory.sh"
}

cmd_status() {
    show_banner
    echo -e "${BOLD}VM Status:${NC}"
    echo ""

    if command -v multipass &> /dev/null; then
        multipass list 2>/dev/null | grep -E "^(dns-|client|webserver|Name)" || echo -e "${DIM}No lab VMs found${NC}"
    else
        echo -e "${CROSS} Multipass not installed"
    fi

    echo ""
    echo -e "${BOLD}DNS Services:${NC}"
    echo ""

    if multipass info dns-primary &>/dev/null 2>&1; then
        local dns_status=$(multipass exec dns-primary -- systemctl is-active named 2>/dev/null || echo "inactive")
        if [ "$dns_status" = "active" ]; then
            echo -e "  ${CHECK} BIND9 on dns-primary: ${GREEN}running${NC}"
        else
            echo -e "  ${CROSS} BIND9 on dns-primary: ${RED}$dns_status${NC}"
        fi
    else
        echo -e "  ${DIM}dns-primary not found${NC}"
    fi
}

cmd_info() {
    show_banner
    echo -e "${BOLD}${YELLOW}DNS Lab Configuration${NC}"
    echo ""
    echo -e "${BOLD}Network:${NC}"
    echo -e "  Subnet:    ${CYAN}${SUBNET:-10.4.27.0/24}${NC}"
    echo ""
    echo -e "${BOLD}Primary DNS Server:${NC}"
    echo -e "  IP:        ${CYAN}${DNS_SERVER_IP:-10.4.27.10}${NC}"
    echo -e "  Hostname:  ${CYAN}${DNS_SERVER_HOSTNAME:-ns1.lab.local}${NC}"
    echo ""
    echo -e "${BOLD}Forward Zone:${NC}"
    echo -e "  Name:      ${CYAN}${PRIMARY_ZONE:-lab.local}${NC}"
    echo ""
    echo -e "${BOLD}Reverse Zone:${NC}"
    echo -e "  Name:      ${CYAN}${REVERSE_ZONE:-27.4.10.in-addr.arpa}${NC}"
    echo ""
    echo -e "${BOLD}Test the DNS:${NC}"
    echo -e "  ${DIM}dig @${DNS_SERVER_IP:-10.4.27.10} www.lab.local${NC}"
    echo -e "  ${DIM}nslookup www.lab.local ${DNS_SERVER_IP:-10.4.27.10}${NC}"
    echo ""
}

cmd_test() {
    show_banner
    "$SCRIPT_DIR/scripts/test-dns.sh"
}

cmd_demo() {
    show_banner
    "$SCRIPT_DIR/scripts/demo-dns.sh"
}

cmd_workshop() {
    "$SCRIPT_DIR/scripts/workshop.sh"
}

cmd_shell() {
    local vm_name="$1"
    if [ -z "$vm_name" ]; then
        echo -e "${CROSS} Please specify the VM name"
        echo -e "${DIM}   Example: ./manager.sh shell dns-primary${NC}"
        exit 1
    fi
    multipass shell "$vm_name"
}

cmd_logs() {
    local vm_name="${1:-dns-primary}"
    echo -e "${INFO} BIND9 logs on $vm_name:"
    echo ""
    multipass exec "$vm_name" -- sudo journalctl -u named -n 50 --no-pager
}

cmd_dig() {
    local query="$1"
    if [ -z "$query" ]; then
        echo -e "${CROSS} Please specify what to look up"
        echo -e "${DIM}   Example: ./manager.sh dig www.lab.local${NC}"
        exit 1
    fi

    "$SCRIPT_DIR/scripts/explain-dig.sh" "$query"
}

cmd_destroy() {
    show_banner
    echo -e "${WARN} ${BOLD}This will delete all lab VMs!${NC}"
    echo ""
    read -p "Are you sure? (y/N) " -n 1 -r
    echo ""

    if [[ $REPLY =~ ^[Yy]$ ]]; then
        "$SCRIPT_DIR/scripts/teardown.sh"
    else
        echo -e "${INFO} Operation cancelled"
    fi
}

# Main
case "${1:-}" in
    setup)
        cmd_setup
        ;;
    theory)
        cmd_theory
        ;;
    workshop)
        cmd_workshop
        ;;
    status)
        cmd_status
        ;;
    info)
        cmd_info
        ;;
    test)
        cmd_test
        ;;
    demo)
        cmd_demo
        ;;
    shell)
        cmd_shell "$2"
        ;;
    logs)
        cmd_logs "$2"
        ;;
    dig)
        cmd_dig "$2"
        ;;
    destroy)
        cmd_destroy
        ;;
    help|--help|-h|"")
        show_help
        ;;
    *)
        echo -e "${CROSS} Unknown command: $1"
        echo -e "${DIM}   Use './manager.sh help' to see available commands${NC}"
        exit 1
        ;;
esac
