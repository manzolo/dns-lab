#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════════
# DNS Server Lab - Prerequisites Check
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

step() {
    echo -ne "  ${ARROW} $1... "
}

step_ok() {
    echo -e "${CHECK} $1"
}

step_fail() {
    echo -e "${CROSS} $1"
}

# Load configuration
source "$PROJECT_DIR/config/network.env"

ERRORS=0

# ═══════════════════════════════════════════════════════════════════════════════
# Check Multipass
# ═══════════════════════════════════════════════════════════════════════════════

step "Checking Multipass installation"
if command -v multipass &> /dev/null; then
    VERSION=$(multipass version | head -1 | awk '{print $2}')
    step_ok "v${VERSION}"
else
    step_fail "not installed"
    echo ""
    echo -e "  ${INFO} ${DIM}Install Multipass: https://multipass.run/install${NC}"
    echo -e "  ${DIM}   Ubuntu: sudo snap install multipass${NC}"
    echo -e "  ${DIM}   macOS:  brew install multipass${NC}"
    ERRORS=$((ERRORS + 1))
fi

# ═══════════════════════════════════════════════════════════════════════════════
# Check Multipass daemon
# ═══════════════════════════════════════════════════════════════════════════════

step "Checking Multipass daemon"
if multipass list &> /dev/null; then
    step_ok "running"
else
    step_fail "not running"
    echo ""
    echo -e "  ${INFO} ${DIM}Try: sudo snap start multipass${NC}"
    ERRORS=$((ERRORS + 1))
fi

# ═══════════════════════════════════════════════════════════════════════════════
# Check disk space
# ═══════════════════════════════════════════════════════════════════════════════

step "Checking available disk space"
AVAILABLE_GB=$(df -BG / | tail -1 | awk '{print $4}' | sed 's/G//')
REQUIRED_GB=10

if [ "$AVAILABLE_GB" -ge "$REQUIRED_GB" ]; then
    step_ok "${AVAILABLE_GB}GB available (need ${REQUIRED_GB}GB)"
else
    step_fail "${AVAILABLE_GB}GB available (need ${REQUIRED_GB}GB)"
    ERRORS=$((ERRORS + 1))
fi

# ═══════════════════════════════════════════════════════════════════════════════
# Check memory
# ═══════════════════════════════════════════════════════════════════════════════

step "Checking available memory"
AVAILABLE_MB=$(free -m | awk '/^Mem:/{print $7}')
REQUIRED_MB=1024

if [ "$AVAILABLE_MB" -ge "$REQUIRED_MB" ]; then
    step_ok "${AVAILABLE_MB}MB available (need ${REQUIRED_MB}MB)"
else
    step_fail "${AVAILABLE_MB}MB available (need ${REQUIRED_MB}MB)"
    ERRORS=$((ERRORS + 1))
fi

# ═══════════════════════════════════════════════════════════════════════════════
# Check for existing VMs
# ═══════════════════════════════════════════════════════════════════════════════

step "Checking for existing lab VMs"
EXISTING_VMS=$(multipass list 2>/dev/null | grep -E "^(dns-primary|client1)" | wc -l || echo "0")

if [ "$EXISTING_VMS" -gt 0 ]; then
    step_ok "found ${EXISTING_VMS} existing VM(s)"
    echo ""
    echo -e "  ${WARN} ${YELLOW}Existing lab VMs detected. They will be reused or recreated.${NC}"
    echo -e "  ${DIM}   Run './manager.sh destroy' first for a clean install.${NC}"
else
    step_ok "none found (clean install)"
fi

# ═══════════════════════════════════════════════════════════════════════════════
# Check network connectivity
# ═══════════════════════════════════════════════════════════════════════════════

step "Checking network connectivity"
if ping -c 1 -W 2 8.8.8.8 &> /dev/null; then
    step_ok "internet reachable"
else
    step_fail "no internet"
    echo ""
    echo -e "  ${WARN} ${YELLOW}Internet required to download packages${NC}"
    ERRORS=$((ERRORS + 1))
fi

# ═══════════════════════════════════════════════════════════════════════════════
# Summary
# ═══════════════════════════════════════════════════════════════════════════════

echo ""
if [ $ERRORS -eq 0 ]; then
    echo -e "  ${CHECK} ${GREEN}All prerequisites met${NC}"
else
    echo -e "  ${CROSS} ${RED}${ERRORS} prerequisite(s) failed${NC}"
    echo ""
    echo -e "  Please fix the issues above and try again."
    exit 1
fi
