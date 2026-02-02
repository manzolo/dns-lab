#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════════
# DNS Server Lab - Create Client VM and Test
# ═══════════════════════════════════════════════════════════════════════════════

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

# Load configuration
source "$PROJECT_DIR/config/network.env"
source "$PROJECT_DIR/config/zones.env"
source "$PROJECT_DIR/.env.runtime" 2>/dev/null || true

# Use actual IP if available
DNS_IP="${DNS_ACTUAL_IP:-$DNS_SERVER_IP}"

# Flag to track if we have a client VM
CLIENT_AVAILABLE=false

# ═══════════════════════════════════════════════════════════════════════════════
# Create Client VM (Optional - will fallback to testing from DNS server)
# ═══════════════════════════════════════════════════════════════════════════════

step "Creating client VM for DNS testing..."

echo ""
echo -e "  ${DIM}┌───────────────────────────────────────────────────────────────┐${NC}"
echo -e "  ${DIM}│${NC} ${CYAN}Why a separate client VM?${NC}                                     ${DIM}│${NC}"
echo -e "  ${DIM}│${NC}                                                               ${DIM}│${NC}"
echo -e "  ${DIM}│${NC} Testing DNS from the server itself always works (localhost). ${DIM}│${NC}"
echo -e "  ${DIM}│${NC} A separate client VM proves the DNS server is:               ${DIM}│${NC}"
echo -e "  ${DIM}│${NC}   • Listening on the network (not just localhost)            ${DIM}│${NC}"
echo -e "  ${DIM}│${NC}   • Accessible from other machines                           ${DIM}│${NC}"
echo -e "  ${DIM}│${NC}   • Properly configured for external queries                 ${DIM}│${NC}"
echo -e "  ${DIM}└───────────────────────────────────────────────────────────────┘${NC}"
echo ""

# Check if client VM exists and is running
if multipass info "$CLIENT1_NAME" &>/dev/null 2>&1; then
    STATE=$(multipass info "$CLIENT1_NAME" --format csv 2>/dev/null | tail -1 | cut -d',' -f2)

    if [ "$STATE" = "Running" ]; then
        step_done "Client VM already running"
        CLIENT_AVAILABLE=true
    elif [ "$STATE" = "Stopped" ]; then
        step "Starting existing client VM..."
        if multipass start "$CLIENT1_NAME" 2>/dev/null; then
            step_done "Client VM started"
            CLIENT_AVAILABLE=true
        else
            step_warn "Failed to start client VM, will test from DNS server"
        fi
    else
        # Unknown or broken state - clean up and try to recreate
        step_warn "Client VM in broken state ($STATE), cleaning up..."
        multipass delete "$CLIENT1_NAME" --purge 2>/dev/null || true
    fi
fi

# Try to create client VM if not available
if [ "$CLIENT_AVAILABLE" = false ]; then
    step "Launching client VM (this may take a moment)..."

    if timeout 180 multipass launch \
        --name "$CLIENT1_NAME" \
        --cpus "$CLIENT_CPUS" \
        --memory "$CLIENT_MEMORY" \
        --disk "$CLIENT_DISK" \
        22.04 2>/dev/null; then

        step_done "Client VM created"
        CLIENT_AVAILABLE=true
    else
        step_warn "Client VM creation failed or timed out"
        step_info "Tests will run from the DNS server instead"
        # Clean up any partial VM
        multipass delete "$CLIENT1_NAME" --purge 2>/dev/null || true
    fi
fi

# Wait for client VM to be ready (if available)
if [ "$CLIENT_AVAILABLE" = true ]; then
    step "Waiting for client VM..."
    READY=false
    for i in {1..30}; do
        if multipass exec "$CLIENT1_NAME" -- echo "ready" &>/dev/null; then
            READY=true
            break
        fi
        sleep 2
    done

    if [ "$READY" = true ]; then
        step_done "Client VM ready"
    else
        step_warn "Client VM not responding, will test from DNS server"
        CLIENT_AVAILABLE=false
    fi
fi

# Determine which VM to run tests from
if [ "$CLIENT_AVAILABLE" = true ]; then
    TEST_VM="$CLIENT1_NAME"
    TEST_FROM="client VM"
else
    TEST_VM="$DNS_SERVER_NAME"
    TEST_FROM="DNS server (localhost tests)"
fi

step_info "Running tests from: $TEST_FROM"

# ═══════════════════════════════════════════════════════════════════════════════
# Install DNS tools (only needed for client VM, DNS server already has them)
# ═══════════════════════════════════════════════════════════════════════════════

if [ "$CLIENT_AVAILABLE" = true ]; then
    step "Installing DNS tools on client..."

    multipass exec "$TEST_VM" -- bash -c "
        sudo apt-get update -qq
        sudo apt-get install -y -qq dnsutils > /dev/null 2>&1
    "

    step_done "DNS tools installed"

    # ═══════════════════════════════════════════════════════════════════════════════
    # Configure client to use our DNS
    # ═══════════════════════════════════════════════════════════════════════════════

    step "Configuring client to use our DNS server..."

    echo ""
    echo -e "  ${DIM}┌───────────────────────────────────────────────────────────────┐${NC}"
    echo -e "  ${DIM}│${NC} ${CYAN}How clients find DNS servers:${NC}                                 ${DIM}│${NC}"
    echo -e "  ${DIM}│${NC}                                                               ${DIM}│${NC}"
    echo -e "  ${DIM}│${NC} Linux uses ${YELLOW}/etc/resolv.conf${NC} to know which DNS servers       ${DIM}│${NC}"
    echo -e "  ${DIM}│${NC} to use. Modern systems (systemd) manage this through:         ${DIM}│${NC}"
    echo -e "  ${DIM}│${NC}   ${YELLOW}systemd-resolved${NC} - System DNS resolver service             ${DIM}│${NC}"
    echo -e "  ${DIM}│${NC}   ${YELLOW}resolvectl${NC}        - CLI tool to configure DNS              ${DIM}│${NC}"
    echo -e "  ${DIM}│${NC}                                                               ${DIM}│${NC}"
    echo -e "  ${DIM}│${NC} We'll configure the client to use ${GREEN}${DNS_IP}${NC} as its DNS.   ${DIM}│${NC}"
    echo -e "  ${DIM}└───────────────────────────────────────────────────────────────┘${NC}"
    echo ""

    # Configure systemd-resolved to use our DNS
    multipass exec "$TEST_VM" -- sudo bash -c "
        mkdir -p /etc/systemd/resolved.conf.d/
        cat > /etc/systemd/resolved.conf.d/dns-lab.conf << EOF
[Resolve]
DNS=${DNS_IP}
Domains=${PRIMARY_ZONE}
EOF
        systemctl restart systemd-resolved
    "

    step_done "Client DNS configured to ${DNS_IP}"
fi

# ═══════════════════════════════════════════════════════════════════════════════
# Run Tests
# ═══════════════════════════════════════════════════════════════════════════════

echo ""
echo -e "  ${BOLD}${YELLOW}Running DNS Tests from ${TEST_FROM}${NC}"
echo ""

# Test 1: Forward Resolution
echo -e "  ${DIM}┌───────────────────────────────────────────────────────────────┐${NC}"
echo -e "  ${DIM}│${NC} ${CYAN}Test 1: Forward Resolution${NC}                                    ${DIM}│${NC}"
echo -e "  ${DIM}│${NC} Query: www.${PRIMARY_ZONE} → IP address                            ${DIM}│${NC}"
echo -e "  ${DIM}└───────────────────────────────────────────────────────────────┘${NC}"
echo ""

echo -e "  ${ARROW} dig @${DNS_IP} www.${PRIMARY_ZONE}"
echo ""

RESULT=$(multipass exec "$TEST_VM" -- dig +short @${DNS_IP} www.${PRIMARY_ZONE} 2>/dev/null || echo "FAILED")

if [ -n "$RESULT" ] && [ "$RESULT" != "FAILED" ]; then
    echo -e "  ${CHECK} ${GREEN}SUCCESS${NC}: www.${PRIMARY_ZONE} → ${CYAN}${RESULT}${NC}"
else
    echo -e "  ${CROSS} ${RED}FAILED${NC}: Could not resolve www.${PRIMARY_ZONE}"
fi

echo ""

# Test 2: Reverse Resolution
echo -e "  ${DIM}┌───────────────────────────────────────────────────────────────┐${NC}"
echo -e "  ${DIM}│${NC} ${CYAN}Test 2: Reverse Resolution (PTR)${NC}                              ${DIM}│${NC}"
echo -e "  ${DIM}│${NC} Query: ${WEB_SERVER_IP} → hostname                                 ${DIM}│${NC}"
echo -e "  ${DIM}└───────────────────────────────────────────────────────────────┘${NC}"
echo ""

echo -e "  ${ARROW} dig @${DNS_IP} -x ${WEB_SERVER_IP}"
echo ""

RESULT=$(multipass exec "$TEST_VM" -- dig +short @${DNS_IP} -x ${WEB_SERVER_IP} 2>/dev/null || echo "FAILED")

if [ -n "$RESULT" ] && [ "$RESULT" != "FAILED" ]; then
    echo -e "  ${CHECK} ${GREEN}SUCCESS${NC}: ${WEB_SERVER_IP} → ${CYAN}${RESULT}${NC}"
else
    echo -e "  ${CROSS} ${RED}FAILED${NC}: Could not reverse resolve ${WEB_SERVER_IP}"
fi

echo ""

# Test 3: NS Record
echo -e "  ${DIM}┌───────────────────────────────────────────────────────────────┐${NC}"
echo -e "  ${DIM}│${NC} ${CYAN}Test 3: Name Server Record${NC}                                    ${DIM}│${NC}"
echo -e "  ${DIM}│${NC} Query: Which servers are authoritative for ${PRIMARY_ZONE}?        ${DIM}│${NC}"
echo -e "  ${DIM}└───────────────────────────────────────────────────────────────┘${NC}"
echo ""

echo -e "  ${ARROW} dig @${DNS_IP} ${PRIMARY_ZONE} NS"
echo ""

RESULT=$(multipass exec "$TEST_VM" -- dig +short @${DNS_IP} ${PRIMARY_ZONE} NS 2>/dev/null || echo "FAILED")

if [ -n "$RESULT" ] && [ "$RESULT" != "FAILED" ]; then
    echo -e "  ${CHECK} ${GREEN}SUCCESS${NC}: NS for ${PRIMARY_ZONE} → ${CYAN}${RESULT}${NC}"
else
    echo -e "  ${CROSS} ${RED}FAILED${NC}: Could not get NS record"
fi

echo ""

# Test 4: MX Record
echo -e "  ${DIM}┌───────────────────────────────────────────────────────────────┐${NC}"
echo -e "  ${DIM}│${NC} ${CYAN}Test 4: Mail Exchange Record${NC}                                  ${DIM}│${NC}"
echo -e "  ${DIM}│${NC} Query: Where should email for ${PRIMARY_ZONE} be sent?             ${DIM}│${NC}"
echo -e "  ${DIM}└───────────────────────────────────────────────────────────────┘${NC}"
echo ""

echo -e "  ${ARROW} dig @${DNS_IP} ${PRIMARY_ZONE} MX"
echo ""

RESULT=$(multipass exec "$TEST_VM" -- dig +short @${DNS_IP} ${PRIMARY_ZONE} MX 2>/dev/null || echo "FAILED")

if [ -n "$RESULT" ] && [ "$RESULT" != "FAILED" ]; then
    echo -e "  ${CHECK} ${GREEN}SUCCESS${NC}: MX for ${PRIMARY_ZONE} → ${CYAN}${RESULT}${NC}"
else
    echo -e "  ${CROSS} ${RED}FAILED${NC}: Could not get MX record"
fi

echo ""

# Test 5: CNAME Record
echo -e "  ${DIM}┌───────────────────────────────────────────────────────────────┐${NC}"
echo -e "  ${DIM}│${NC} ${CYAN}Test 5: CNAME (Alias) Record${NC}                                  ${DIM}│${NC}"
echo -e "  ${DIM}│${NC} Query: webmail.${PRIMARY_ZONE} → canonical name                    ${DIM}│${NC}"
echo -e "  ${DIM}└───────────────────────────────────────────────────────────────┘${NC}"
echo ""

echo -e "  ${ARROW} dig @${DNS_IP} webmail.${PRIMARY_ZONE} CNAME"
echo ""

RESULT=$(multipass exec "$TEST_VM" -- dig +short @${DNS_IP} webmail.${PRIMARY_ZONE} CNAME 2>/dev/null || echo "FAILED")

if [ -n "$RESULT" ] && [ "$RESULT" != "FAILED" ]; then
    echo -e "  ${CHECK} ${GREEN}SUCCESS${NC}: webmail.${PRIMARY_ZONE} → ${CYAN}${RESULT}${NC}"
else
    echo -e "  ${CROSS} ${RED}FAILED${NC}: Could not get CNAME record"
fi

echo ""

# Test 6: External Resolution (Forwarders)
echo -e "  ${DIM}┌───────────────────────────────────────────────────────────────┐${NC}"
echo -e "  ${DIM}│${NC} ${CYAN}Test 6: External Resolution (via Forwarders)${NC}                  ${DIM}│${NC}"
echo -e "  ${DIM}│${NC} Query: Can we resolve external domains like google.com?        ${DIM}│${NC}"
echo -e "  ${DIM}└───────────────────────────────────────────────────────────────┘${NC}"
echo ""

echo -e "  ${ARROW} dig @${DNS_IP} google.com"
echo ""

RESULT=$(multipass exec "$TEST_VM" -- dig +short @${DNS_IP} google.com 2>/dev/null | head -1 || echo "FAILED")

if [ -n "$RESULT" ] && [ "$RESULT" != "FAILED" ]; then
    echo -e "  ${CHECK} ${GREEN}SUCCESS${NC}: google.com → ${CYAN}${RESULT}${NC}"
    echo -e "  ${INFO} ${DIM}This proves our forwarders (8.8.8.8, 1.1.1.1) are working!${NC}"
else
    echo -e "  ${CROSS} ${RED}FAILED${NC}: Could not resolve google.com"
fi

echo ""
step_done "All DNS tests completed"

# ═══════════════════════════════════════════════════════════════════════════════
# Setup MOTD (Message of the Day) on Client
# ═══════════════════════════════════════════════════════════════════════════════

if [ "$CLIENT_AVAILABLE" = true ]; then
    step "Setting up welcome message (MOTD) on client..."

    multipass exec "$CLIENT1_NAME" -- sudo bash -c "
# Disable default MOTD components
chmod -x /etc/update-motd.d/* 2>/dev/null || true

# Create custom MOTD
cat > /etc/update-motd.d/00-dns-lab << 'MOTDEOF'
#!/bin/bash

# Colors
CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
DIM='\033[2m'
BOLD='\033[1m'
NC='\033[0m'

echo \"\"
echo -e \"\${BOLD}\${CYAN}╔═══════════════════════════════════════════════════════════════════╗\${NC}\"
echo -e \"\${BOLD}\${CYAN}║\${NC}  💻  \${BOLD}DNS Server Lab - Client Test Machine\${NC}                       \${BOLD}\${CYAN}║\${NC}\"
echo -e \"\${BOLD}\${CYAN}╚═══════════════════════════════════════════════════════════════════╝\${NC}\"
echo \"\"
echo -e \"\${BOLD}\${YELLOW}🖧  DNS Server: DNS_IP_PLACEHOLDER\${NC}\"
echo -e \"\${BOLD}\${YELLOW}🌐 Zone: PRIMARY_ZONE_PLACEHOLDER\${NC}\"
echo \"\"
echo -e \"\${BOLD}\${YELLOW}🔍 DNS Query Commands:\${NC}\"
echo -e \"   \${CYAN}dig @DNS_IP_PLACEHOLDER www.PRIMARY_ZONE_PLACEHOLDER\${NC}    - Forward lookup\"
echo -e \"   \${CYAN}dig @DNS_IP_PLACEHOLDER -x WEB_IP_PLACEHOLDER\${NC}    - Reverse lookup\"
echo -e \"   \${CYAN}dig @DNS_IP_PLACEHOLDER PRIMARY_ZONE_PLACEHOLDER NS\${NC}     - Name servers\"
echo -e \"   \${CYAN}dig @DNS_IP_PLACEHOLDER PRIMARY_ZONE_PLACEHOLDER MX\${NC}     - Mail servers\"
echo -e \"   \${CYAN}dig @DNS_IP_PLACEHOLDER PRIMARY_ZONE_PLACEHOLDER SOA\${NC}    - Zone authority\"
echo \"\"
echo -e \"\${BOLD}\${YELLOW}📋 Useful Options:\${NC}\"
echo -e \"   \${CYAN}dig +short ...\${NC}                  - Show only the answer\"
echo -e \"   \${CYAN}dig +trace ...\${NC}                  - Trace the full resolution path\"
echo -e \"   \${CYAN}dig +noall +answer ...\${NC}          - Show only answer section\"
echo \"\"
echo -e \"\${BOLD}\${YELLOW}🧪 Quick Tests:\${NC}\"
echo -e \"   \${CYAN}nslookup www.PRIMARY_ZONE_PLACEHOLDER DNS_IP_PLACEHOLDER\${NC}\"
echo -e \"   \${CYAN}host www.PRIMARY_ZONE_PLACEHOLDER DNS_IP_PLACEHOLDER\${NC}\"
echo -e \"   \${CYAN}dig @DNS_IP_PLACEHOLDER google.com\${NC}   - Test external resolution\"
echo \"\"
MOTDEOF

chmod +x /etc/update-motd.d/00-dns-lab
"

    # Replace placeholders with actual values
    multipass exec "$CLIENT1_NAME" -- sudo sed -i "s/DNS_IP_PLACEHOLDER/${DNS_IP}/g" /etc/update-motd.d/00-dns-lab
    multipass exec "$CLIENT1_NAME" -- sudo sed -i "s/PRIMARY_ZONE_PLACEHOLDER/${PRIMARY_ZONE}/g" /etc/update-motd.d/00-dns-lab
    multipass exec "$CLIENT1_NAME" -- sudo sed -i "s/WEB_IP_PLACEHOLDER/${WEB_SERVER_IP}/g" /etc/update-motd.d/00-dns-lab

    step_done "MOTD configured on client"
fi
