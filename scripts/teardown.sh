#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════════
# DNS Server Lab - Teardown Script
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
ARROW="${CYAN}→${NC}"
CROSS="${RED}✗${NC}"
WARN="${YELLOW}⚠${NC}"
INFO="${BLUE}ℹ${NC}"

# Load configuration
source "$PROJECT_DIR/config/network.env"

echo ""
echo -e "${YELLOW}╔════════════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${YELLOW}║${NC}                                                                        ${YELLOW}║${NC}"
echo -e "${YELLOW}║${NC}   ${BOLD}DNS Server Lab - Teardown${NC}                                           ${YELLOW} ║${NC}"
echo -e "${YELLOW}║${NC}   ${DIM}Removing all lab VMs and cleaning up${NC}                                ${YELLOW} ║${NC}"
echo -e "${YELLOW}║${NC}                                                                        ${YELLOW}║${NC}"
echo -e "${YELLOW}╚════════════════════════════════════════════════════════════════════════╝${NC}"
echo ""

# List of VMs to delete
VMS=("$DNS_SERVER_NAME" "$DNS_SECONDARY_NAME" "$CLIENT1_NAME" "$CLIENT2_NAME" "$WEB_SERVER_NAME")

DELETED=0

for VM in "${VMS[@]}"; do
    if multipass info "$VM" &>/dev/null 2>&1; then
        echo -e "  ${ARROW} Deleting ${CYAN}${VM}${NC}..."
        multipass delete "$VM" --purge 2>/dev/null || true
        echo -e "  ${CHECK} ${VM} deleted"
        DELETED=$((DELETED + 1))
    fi
done

# Clean up runtime env file
if [ -f "$PROJECT_DIR/.env.runtime" ]; then
    rm -f "$PROJECT_DIR/.env.runtime"
    echo -e "  ${CHECK} Runtime configuration cleaned"
fi

echo ""
if [ $DELETED -gt 0 ]; then
    echo -e "${CHECK} ${GREEN}Cleanup complete!${NC} Removed ${DELETED} VM(s)."
else
    echo -e "${INFO} No lab VMs found to delete."
fi
echo ""
echo -e "${DIM}To recreate the lab, run: ./manager.sh setup${NC}"
echo ""
