#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════════
# DNS Server Lab - Create DNS Server VM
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
INFO="${BLUE}ℹ${NC}"

step() {
    echo -e "  ${ARROW} $1"
}

step_done() {
    echo -e "  ${CHECK} $1"
}

step_info() {
    echo -e "  ${INFO} ${DIM}$1${NC}"
}

# Load configuration
source "$PROJECT_DIR/config/network.env"

# ═══════════════════════════════════════════════════════════════════════════════
# Check if VM exists
# ═══════════════════════════════════════════════════════════════════════════════

if multipass info "$DNS_SERVER_NAME" &>/dev/null 2>&1; then
    step_info "VM '$DNS_SERVER_NAME' already exists"

    # Check if it's running
    STATE=$(multipass info "$DNS_SERVER_NAME" --format csv | tail -1 | cut -d',' -f2)

    if [ "$STATE" != "Running" ]; then
        step "Starting existing VM..."
        multipass start "$DNS_SERVER_NAME"
        step_done "VM started"
    else
        step_done "VM is already running"
    fi
else
    # ═══════════════════════════════════════════════════════════════════════════════
    # Create new VM
    # ═══════════════════════════════════════════════════════════════════════════════

    step "Creating VM '${DNS_SERVER_NAME}'..."
    step_info "Resources: ${DNS_SERVER_CPUS} CPU, ${DNS_SERVER_MEMORY} RAM, ${DNS_SERVER_DISK} disk"

    echo ""
    echo -e "  ${DIM}┌─────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "  ${DIM}│${NC} ${CYAN}multipass launch${NC} creates a lightweight Ubuntu VM using:             ${DIM}│${NC}"
    echo -e "  ${DIM}│${NC}                                                                     ${DIM}│${NC}"
    echo -e "  ${DIM}│${NC}   • ${YELLOW}--name${NC}   : VM name (dns-primary)                                ${DIM}│${NC}"
    echo -e "  ${DIM}│${NC}   • ${YELLOW}--cpus${NC}   : Number of virtual CPUs                               ${DIM}│${NC}"
    echo -e "  ${DIM}│${NC}   • ${YELLOW}--memory${NC} : RAM allocation                                       ${DIM}│${NC}"
    echo -e "  ${DIM}│${NC}   • ${YELLOW}--disk${NC}   : Virtual disk size                                    ${DIM}│${NC}"
    echo -e "  ${DIM}│${NC}                                                                     ${DIM}│${NC}"
    echo -e "  ${DIM}│${NC} VMs are isolated environments - perfect for testing DNS configs!    ${DIM}│${NC}"
    echo -e "  ${DIM}└─────────────────────────────────────────────────────────────────────┘${NC}"
    echo ""

    multipass launch \
        --name "$DNS_SERVER_NAME" \
        --cpus "$DNS_SERVER_CPUS" \
        --memory "$DNS_SERVER_MEMORY" \
        --disk "$DNS_SERVER_DISK" \
        22.04

    step_done "VM created successfully"
fi

# ═══════════════════════════════════════════════════════════════════════════════
# Wait for VM to be ready
# ═══════════════════════════════════════════════════════════════════════════════

step "Waiting for VM to be ready..."

for i in {1..30}; do
    if multipass exec "$DNS_SERVER_NAME" -- echo "ready" &>/dev/null; then
        break
    fi
    sleep 2
done

step_done "VM is ready"

# ═══════════════════════════════════════════════════════════════════════════════
# Get VM IP
# ═══════════════════════════════════════════════════════════════════════════════

VM_IP=$(multipass info "$DNS_SERVER_NAME" --format csv | tail -1 | cut -d',' -f3)

step "VM IP address: ${CYAN}${VM_IP}${NC}"

echo ""
echo -e "  ${DIM}┌─────────────────────────────────────────────────────────────────────┐${NC}"
echo -e "  ${DIM}│${NC} ${YELLOW}Note on IP addresses:${NC}                                               ${DIM}│${NC}"
echo -e "  ${DIM}│${NC}                                                                     ${DIM}│${NC}"
echo -e "  ${DIM}│${NC} Multipass assigns IPs dynamically from its internal network.        ${DIM}│${NC}"
echo -e "  ${DIM}│${NC} The VM got: ${GREEN}${VM_IP}${NC}                                              ${DIM}│${NC}"
echo -e "  ${DIM}│${NC}                                                                     ${DIM}│${NC}"
echo -e "  ${DIM}│${NC} In production, you'd use static IPs. For this lab, we'll use        ${DIM}│${NC}"
echo -e "  ${DIM}│${NC} the dynamically assigned IP and update our configs accordingly.     ${DIM}│${NC}"
echo -e "  ${DIM}└─────────────────────────────────────────────────────────────────────┘${NC}"
echo ""

# Save the actual IP for later scripts
echo "DNS_ACTUAL_IP=$VM_IP" > "$PROJECT_DIR/.env.runtime"

step_done "DNS Server VM ready at ${GREEN}${VM_IP}${NC}"
