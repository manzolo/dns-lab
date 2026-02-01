#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════════
# DNS Server Lab - Theory Module
# ═══════════════════════════════════════════════════════════════════════════════
# This script explains DNS theory without installing anything.
# Perfect for understanding concepts before diving into practice.
# ═══════════════════════════════════════════════════════════════════════════════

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
BOOK="${MAGENTA}📖${NC}"
ARROW="${CYAN}→${NC}"
INFO="${BLUE}ℹ${NC}"

pause() {
    echo ""
    if [ -t 0 ]; then
        read -p "$(echo -e "${DIM}Press Enter to continue...${NC}")"
    else
        # Non-interactive mode - just add a small delay
        sleep 1
    fi
    echo ""
}

clear_section() {
    echo ""
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
}

# ═══════════════════════════════════════════════════════════════════════════════
# CHAPTER 1: What is DNS?
# ═══════════════════════════════════════════════════════════════════════════════

echo ""
echo -e "${BOLD}${CYAN}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BOLD}${CYAN}║${NC}  ${BOOK} ${BOLD}Chapter 1: What is DNS?${NC}                                  ${BOLD}${CYAN}║${NC}"
echo -e "${BOLD}${CYAN}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

echo -e "${BOLD}DNS = Domain Name System${NC}"
echo ""
echo -e "DNS is like the ${YELLOW}phone book of the internet${NC}."
echo ""
echo -e "When you type ${CYAN}www.google.com${NC} in your browser, your computer"
echo -e "doesn't actually know where Google's servers are located."
echo ""
echo -e "It needs to convert that human-readable name into an ${GREEN}IP address${NC}"
echo -e "like ${GREEN}142.250.180.68${NC} - which is the actual 'address' on the internet."
echo ""
echo -e "${BOLD}Without DNS:${NC}"
echo -e "  ${DIM}You would have to memorize: 142.250.180.68 instead of google.com${NC}"
echo -e "  ${DIM}And: 157.240.1.35 instead of facebook.com${NC}"
echo -e "  ${DIM}And thousands more...${NC}"

pause

# ═══════════════════════════════════════════════════════════════════════════════
# CHAPTER 2: How DNS Resolution Works
# ═══════════════════════════════════════════════════════════════════════════════

clear_section

echo -e "${BOLD}${CYAN}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BOLD}${CYAN}║${NC}  ${BOOK} ${BOLD}Chapter 2: How DNS Resolution Works${NC}                      ${BOLD}${CYAN}║${NC}"
echo -e "${BOLD}${CYAN}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

echo -e "When you visit ${CYAN}www.example.com${NC}, here's what happens:"
echo ""
echo -e "${BOLD}Step 1: Browser Cache${NC}"
echo -e "  ${ARROW} Your browser first checks if it already knows the IP"
echo -e "  ${DIM}   (from a recent visit)${NC}"
echo ""
echo -e "${BOLD}Step 2: Operating System Cache${NC}"
echo -e "  ${ARROW} If not found, asks the OS (which also caches DNS)"
echo -e "  ${DIM}   Linux: systemd-resolved or nscd${NC}"
echo -e "  ${DIM}   Windows: DNS Client service${NC}"
echo ""
echo -e "${BOLD}Step 3: Recursive Resolver${NC}"
echo -e "  ${ARROW} If still not found, asks your configured DNS server"
echo -e "  ${DIM}   Usually your ISP's DNS or 8.8.8.8 (Google) or 1.1.1.1 (Cloudflare)${NC}"
echo ""
echo -e "${BOLD}Step 4: Root Servers${NC}"
echo -e "  ${ARROW} The resolver asks a root server: \"Who handles .com?\""
echo -e "  ${DIM}   There are 13 root server clusters worldwide (a.root-servers.net to m.)${NC}"
echo ""
echo -e "${BOLD}Step 5: TLD Servers${NC}"
echo -e "  ${ARROW} Root says: \"Ask the .com TLD servers\""
echo -e "  ${ARROW} Resolver asks .com: \"Who handles example.com?\""
echo ""
echo -e "${BOLD}Step 6: Authoritative Server${NC}"
echo -e "  ${ARROW} .com says: \"Ask ns1.example.com\""
echo -e "  ${ARROW} Resolver asks ns1.example.com: \"What's the IP of www?\""
echo -e "  ${ARROW} ${GREEN}Answer: 93.184.216.34${NC}"

pause

echo ""
echo -e "${BOLD}Visual representation:${NC}"
echo ""
echo -e "  ${DIM}┌─────────────┐${NC}"
echo -e "  ${DIM}│${NC}  ${CYAN}Browser${NC}    ${DIM}│${NC}  \"I need www.example.com\""
echo -e "  ${DIM}└──────┬──────┘${NC}"
echo -e "         ${DIM}│${NC}"
echo -e "         ${DIM}▼${NC}"
echo -e "  ${DIM}┌─────────────┐${NC}"
echo -e "  ${DIM}│${NC}  ${CYAN}Resolver${NC}   ${DIM}│${NC}  Your DNS server (8.8.8.8)"
echo -e "  ${DIM}└──────┬──────┘${NC}"
echo -e "         ${DIM}│${NC}"
echo -e "    ${DIM}┌────┴────────────┬──────────────────┐${NC}"
echo -e "    ${DIM}▼${NC}                 ${DIM}▼${NC}                  ${DIM}▼${NC}"
echo -e "  ${DIM}┌────────┐${NC}     ${DIM}┌────────┐${NC}     ${DIM}┌───────────────┐${NC}"
echo -e "  ${DIM}│${NC} ${YELLOW}Root${NC}   ${DIM}│${NC}     ${DIM}│${NC} ${YELLOW}.com${NC}   ${DIM}│${NC}     ${DIM}│${NC} ${GREEN}example.com${NC}   ${DIM}│${NC}"
echo -e "  ${DIM}│${NC} ${DIM}Server${NC} ${DIM}│${NC}     ${DIM}│${NC} ${DIM}TLD${NC}    ${DIM}│${NC}     ${DIM}│${NC} ${DIM}Authoritative${NC} ${DIM}│${NC}"
echo -e "  ${DIM}└────────┘${NC}     ${DIM}└────────┘${NC}     ${DIM}└───────────────┘${NC}"

pause

# ═══════════════════════════════════════════════════════════════════════════════
# CHAPTER 3: DNS Record Types
# ═══════════════════════════════════════════════════════════════════════════════

clear_section

echo -e "${BOLD}${CYAN}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BOLD}${CYAN}║${NC}  ${BOOK} ${BOLD}Chapter 3: DNS Record Types${NC}                              ${BOLD}${CYAN}║${NC}"
echo -e "${BOLD}${CYAN}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

echo -e "DNS stores different types of records. Here are the most important ones:"
echo ""

echo -e "${BOLD}${GREEN}A Record${NC} (Address)"
echo -e "  ${ARROW} Maps a hostname to an IPv4 address"
echo -e "  ${DIM}   Example: www.example.com → 93.184.216.34${NC}"
echo ""

echo -e "${BOLD}${GREEN}AAAA Record${NC} (IPv6 Address)"
echo -e "  ${ARROW} Maps a hostname to an IPv6 address"
echo -e "  ${DIM}   Example: www.example.com → 2606:2800:220:1:248:1893:25c8:1946${NC}"
echo ""

echo -e "${BOLD}${GREEN}CNAME Record${NC} (Canonical Name)"
echo -e "  ${ARROW} Creates an alias pointing to another hostname"
echo -e "  ${DIM}   Example: mail.example.com → mailserver.example.com${NC}"
echo -e "  ${DIM}   Useful for pointing multiple names to the same server${NC}"
echo ""

echo -e "${BOLD}${GREEN}MX Record${NC} (Mail Exchange)"
echo -e "  ${ARROW} Specifies mail servers for a domain"
echo -e "  ${DIM}   Example: example.com MX 10 mail.example.com${NC}"
echo -e "  ${DIM}   The number (10) is priority - lower = higher priority${NC}"
echo ""

pause

echo -e "${BOLD}${GREEN}NS Record${NC} (Name Server)"
echo -e "  ${ARROW} Specifies authoritative DNS servers for a zone"
echo -e "  ${DIM}   Example: example.com NS ns1.example.com${NC}"
echo -e "  ${DIM}   Tells the world \"these servers know about this domain\"${NC}"
echo ""

echo -e "${BOLD}${GREEN}PTR Record${NC} (Pointer)"
echo -e "  ${ARROW} Reverse lookup: IP → hostname"
echo -e "  ${DIM}   Example: 34.216.184.93.in-addr.arpa → www.example.com${NC}"
echo -e "  ${DIM}   Used for reverse DNS, spam filtering, logging${NC}"
echo ""

echo -e "${BOLD}${GREEN}TXT Record${NC} (Text)"
echo -e "  ${ARROW} Stores arbitrary text data"
echo -e "  ${DIM}   Used for: SPF (email security), DKIM, domain verification${NC}"
echo -e "  ${DIM}   Example: \"v=spf1 include:_spf.google.com ~all\"${NC}"
echo ""

echo -e "${BOLD}${GREEN}SOA Record${NC} (Start of Authority)"
echo -e "  ${ARROW} Contains zone metadata"
echo -e "  ${DIM}   Primary nameserver, admin email, serial number, timers${NC}"
echo -e "  ${DIM}   Every zone must have exactly one SOA record${NC}"

pause

# ═══════════════════════════════════════════════════════════════════════════════
# CHAPTER 4: Zone Files
# ═══════════════════════════════════════════════════════════════════════════════

clear_section

echo -e "${BOLD}${CYAN}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BOLD}${CYAN}║${NC}  ${BOOK} ${BOLD}Chapter 4: Zone Files${NC}                                    ${BOLD}${CYAN}║${NC}"
echo -e "${BOLD}${CYAN}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

echo -e "A ${YELLOW}zone file${NC} is a text file that contains all DNS records for a domain."
echo ""
echo -e "Here's an example zone file for ${CYAN}lab.local${NC}:"
echo ""
echo -e "${DIM}┌──────────────────────────────────────────────────────────┐${NC}"
echo -e "${DIM}│${NC} ${GREEN}\$TTL 604800${NC}                                              ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}@   IN  SOA ns1.lab.local. admin.lab.local. (${NC}            ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}            2026020101  ; Serial (YYYYMMDDNN)${NC}            ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}            604800      ; Refresh (7 days)${NC}               ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}            86400       ; Retry (1 day)${NC}                  ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}            2419200     ; Expire (28 days)${NC}               ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}            604800 )    ; Negative TTL (7 days)${NC}          ${DIM}│${NC}"
echo -e "${DIM}│${NC}                                                          ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${CYAN}; Name servers${NC}                                           ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}@       IN  NS      ns1.lab.local.${NC}                       ${DIM}│${NC}"
echo -e "${DIM}│${NC}                                                          ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${CYAN}; A records (hostname -> IP)${NC}                             ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}ns1     IN  A       10.4.27.10${NC}                           ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}www     IN  A       10.4.27.30${NC}                           ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}mail    IN  A       10.4.27.40${NC}                           ${DIM}│${NC}"
echo -e "${DIM}│${NC}                                                          ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${CYAN}; CNAME records (aliases)${NC}                                ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}ftp     IN  CNAME   www.lab.local.${NC}                       ${DIM}│${NC}"
echo -e "${DIM}│${NC}                                                          ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${CYAN}; MX records (mail servers)${NC}                              ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}@       IN  MX  10  mail.lab.local.${NC}                      ${DIM}│${NC}"
echo -e "${DIM}└──────────────────────────────────────────────────────────┘${NC}"
echo ""

echo -e "${BOLD}Important syntax rules:${NC}"
echo -e "  ${ARROW} ${YELLOW}@${NC} means \"this domain\" (lab.local in this case)"
echo -e "  ${ARROW} Names ending with ${YELLOW}.${NC} are fully qualified (absolute)"
echo -e "  ${ARROW} Names without ${YELLOW}.${NC} are relative to the zone"
echo -e "  ${ARROW} ${YELLOW}\$TTL${NC} sets default Time To Live for all records"

pause

# ═══════════════════════════════════════════════════════════════════════════════
# CHAPTER 5: BIND9 - The DNS Server
# ═══════════════════════════════════════════════════════════════════════════════

clear_section

echo -e "${BOLD}${CYAN}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BOLD}${CYAN}║${NC}  ${BOOK} ${BOLD}Chapter 5: BIND9 - The DNS Server${NC}                        ${BOLD}${CYAN}║${NC}"
echo -e "${BOLD}${CYAN}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

echo -e "${YELLOW}BIND${NC} (Berkeley Internet Name Domain) is the most widely used DNS software."
echo ""
echo -e "BIND9 is the current version, running on most DNS servers worldwide."
echo ""
echo -e "${BOLD}Key configuration files:${NC}"
echo ""
echo -e "  ${GREEN}/etc/bind/named.conf${NC}"
echo -e "  ${DIM}   Main configuration file (usually includes others)${NC}"
echo ""
echo -e "  ${GREEN}/etc/bind/named.conf.options${NC}"
echo -e "  ${DIM}   Server options: forwarders, recursion, listening addresses${NC}"
echo ""
echo -e "  ${GREEN}/etc/bind/named.conf.local${NC}"
echo -e "  ${DIM}   Zone definitions: which zones this server is authoritative for${NC}"
echo ""
echo -e "  ${GREEN}/etc/bind/zones/${NC}"
echo -e "  ${DIM}   Directory containing zone files${NC}"

pause

echo ""
echo -e "${BOLD}Example named.conf.options:${NC}"
echo ""
echo -e "${DIM}┌────────────────────────────────────────────────────────┐${NC}"
echo -e "${DIM}│${NC} ${GREEN}options {${NC}                                              ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}    directory \"/var/cache/bind\";${NC}                       ${DIM}│${NC}"
echo -e "${DIM}│${NC}                                                        ${DIM}│${NC}"
echo -e "${DIM}│${NC}     ${CYAN}// Who can query this server${NC}                       ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}    allow-query { any; };${NC}                              ${DIM}│${NC}"
echo -e "${DIM}│${NC}                                                        ${DIM}│${NC}"
echo -e "${DIM}│${NC}     ${CYAN}// Enable recursion (resolve external domains)${NC}     ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}    recursion yes;${NC}                                     ${DIM}│${NC}"
echo -e "${DIM}│${NC}                                                        ${DIM}│${NC}"
echo -e "${DIM}│${NC}     ${CYAN}// Forward unknown queries to these servers${NC}        ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}    forwarders {${NC}                                       ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}        8.8.8.8;    // Google DNS${NC}                      ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}        1.1.1.1;    // Cloudflare DNS${NC}                  ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}    };${NC}                                                 ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}};${NC}                                                     ${DIM}│${NC}"
echo -e "${DIM}└────────────────────────────────────────────────────────┘${NC}"

pause

echo ""
echo -e "${BOLD}Example named.conf.local:${NC}"
echo ""
echo -e "${DIM}┌──────────────────────────────────────────────────────┐${NC}"
echo -e "${DIM}│${NC} ${CYAN}// Forward zone: name -> IP${NC}                          ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}zone \"lab.local\" {${NC}                                   ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}    type master;${NC}                                     ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}    file \"/etc/bind/zones/db.lab.local\";${NC}             ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}};${NC}                                                   ${DIM}│${NC}"
echo -e "${DIM}│${NC}                                                      ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${CYAN}// Reverse zone: IP -> name${NC}                          ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}zone \"27.4.10.in-addr.arpa\" {${NC}                        ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}    type master;${NC}                                     ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}    file \"/etc/bind/zones/db.27.4.10\";${NC}               ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}};${NC}                                                   ${DIM}│${NC}"
echo -e "${DIM}└──────────────────────────────────────────────────────┘${NC}"

pause

# ═══════════════════════════════════════════════════════════════════════════════
# CHAPTER 6: Reverse DNS
# ═══════════════════════════════════════════════════════════════════════════════

clear_section

echo -e "${BOLD}${CYAN}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BOLD}${CYAN}║${NC}  ${BOOK} ${BOLD}Chapter 6: Reverse DNS (PTR Records)${NC}                     ${BOLD}${CYAN}║${NC}"
echo -e "${BOLD}${CYAN}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

echo -e "Reverse DNS does the opposite of forward DNS:"
echo -e "  ${CYAN}Forward:${NC}  hostname → IP address"
echo -e "  ${CYAN}Reverse:${NC}  IP address → hostname"
echo ""

echo -e "${BOLD}Why is reverse DNS important?${NC}"
echo ""
echo -e "  ${ARROW} ${YELLOW}Email servers${NC} check reverse DNS to verify sender legitimacy"
echo -e "  ${ARROW} ${YELLOW}Logging${NC} - makes logs more readable (IPs become hostnames)"
echo -e "  ${ARROW} ${YELLOW}Security${NC} - helps identify the source of connections"
echo -e "  ${ARROW} ${YELLOW}Troubleshooting${NC} - traceroute shows hostnames"
echo ""

echo -e "${BOLD}How reverse zones work:${NC}"
echo ""
echo -e "For IP ${GREEN}10.4.27.30${NC}:"
echo -e "  1. Reverse the octets: ${CYAN}30.27.4.10${NC}"
echo -e "  2. Add ${CYAN}.in-addr.arpa${NC}"
echo -e "  3. Result: ${CYAN}30.27.4.10.in-addr.arpa${NC}"
echo ""
echo -e "The zone is named by network (${CYAN}27.4.10.in-addr.arpa${NC} for 10.4.27.0/24)"

pause

echo ""
echo -e "${BOLD}Example reverse zone file:${NC}"
echo ""
echo -e "${DIM}┌──────────────────────────────────────────────────────────────┐${NC}"
echo -e "${DIM}│${NC} ${GREEN}\$TTL 604800${NC}                                                  ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}@   IN  SOA ns1.lab.local. admin.lab.local. (${NC}                ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}            2026020101 604800 86400 2419200 604800 )${NC}         ${DIM}│${NC}"
echo -e "${DIM}│${NC}                                                              ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}@       IN  NS      ns1.lab.local.${NC}                           ${DIM}│${NC}"
echo -e "${DIM}│${NC}                                                              ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${CYAN}; PTR records (IP -> hostname)${NC}                               ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${CYAN}; Only the last octet is used (relative to zone)${NC}             ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}10      IN  PTR     ns1.lab.local.${NC}       ${DIM}; 10.4.27.10${NC}        ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}30      IN  PTR     www.lab.local.${NC}       ${DIM}; 10.4.27.30${NC}        ${DIM}│${NC}"
echo -e "${DIM}│${NC} ${GREEN}40      IN  PTR     mail.lab.local.${NC}      ${DIM}; 10.4.27.40${NC}        ${DIM}│${NC}"
echo -e "${DIM}└──────────────────────────────────────────────────────────────┘${NC}"

pause

# ═══════════════════════════════════════════════════════════════════════════════
# CHAPTER 7: Testing DNS
# ═══════════════════════════════════════════════════════════════════════════════

clear_section

echo -e "${BOLD}${CYAN}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BOLD}${CYAN}║${NC}  ${BOOK} ${BOLD}Chapter 7: Testing DNS${NC}                                   ${BOLD}${CYAN}║${NC}"
echo -e "${BOLD}${CYAN}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

echo -e "${BOLD}Essential DNS testing tools:${NC}"
echo ""

echo -e "${GREEN}dig${NC} (Domain Information Groper)"
echo -e "  The most powerful DNS testing tool"
echo ""
echo -e "  ${DIM}# Basic query${NC}"
echo -e "  ${CYAN}dig www.example.com${NC}"
echo ""
echo -e "  ${DIM}# Query specific server${NC}"
echo -e "  ${CYAN}dig @8.8.8.8 www.example.com${NC}"
echo ""
echo -e "  ${DIM}# Query specific record type${NC}"
echo -e "  ${CYAN}dig www.example.com MX${NC}"
echo -e "  ${CYAN}dig www.example.com AAAA${NC}"
echo ""
echo -e "  ${DIM}# Reverse lookup${NC}"
echo -e "  ${CYAN}dig -x 93.184.216.34${NC}"
echo ""
echo -e "  ${DIM}# Short answer only${NC}"
echo -e "  ${CYAN}dig +short www.example.com${NC}"

pause

echo ""
echo -e "${GREEN}nslookup${NC} (Name Server Lookup)"
echo -e "  Simpler tool, available on Windows too"
echo ""
echo -e "  ${CYAN}nslookup www.example.com${NC}"
echo -e "  ${CYAN}nslookup www.example.com 8.8.8.8${NC}"
echo ""

echo -e "${GREEN}host${NC}"
echo -e "  Quick and simple DNS lookup"
echo ""
echo -e "  ${CYAN}host www.example.com${NC}"
echo -e "  ${CYAN}host 93.184.216.34${NC}  ${DIM}(reverse lookup)${NC}"
echo ""

echo -e "${GREEN}named-checkconf${NC} & ${GREEN}named-checkzone${NC}"
echo -e "  BIND9 tools to validate configuration"
echo ""
echo -e "  ${CYAN}named-checkconf /etc/bind/named.conf${NC}"
echo -e "  ${CYAN}named-checkzone lab.local /etc/bind/zones/db.lab.local${NC}"

pause

# ═══════════════════════════════════════════════════════════════════════════════
# Summary
# ═══════════════════════════════════════════════════════════════════════════════

clear_section

echo -e "${BOLD}${CYAN}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BOLD}${CYAN}║${NC}  ${BOOK} ${BOLD}Summary${NC}                                                  ${BOLD}${CYAN}║${NC}"
echo -e "${BOLD}${CYAN}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

echo -e "You've learned:"
echo ""
echo -e "  ${GREEN}✓${NC} What DNS is and why it's essential"
echo -e "  ${GREEN}✓${NC} How DNS resolution works (the query chain)"
echo -e "  ${GREEN}✓${NC} DNS record types (A, AAAA, CNAME, MX, NS, PTR, TXT, SOA)"
echo -e "  ${GREEN}✓${NC} Zone file syntax and structure"
echo -e "  ${GREEN}✓${NC} BIND9 configuration files"
echo -e "  ${GREEN}✓${NC} Reverse DNS and PTR records"
echo -e "  ${GREEN}✓${NC} DNS testing tools (dig, nslookup, host)"
echo ""

echo -e "${BOLD}${YELLOW}Ready to practice?${NC}"
echo ""
echo -e "Run ${CYAN}./manager.sh setup${NC} to create a real DNS server"
echo -e "and see all of this in action!"
echo ""
