# DNS Server Lab

An educational lab to learn how to configure a DNS server from scratch using BIND9.

Every step of the build explains **what** it's doing and **why**, making it perfect for learning DNS concepts hands-on.

## Features

- Step-by-step DNS server setup with detailed explanations
- Theory mode to learn concepts without installing anything
- **Interactive workshop** - hands-on learning with real commands
- Forward and reverse DNS zones
- Complete test suite
- Interactive demo of DNS queries

## Prerequisites

- [Multipass](https://multipass.run/install) installed
- Internet connection (for package downloads)
- ~2GB free disk space
- ~1GB free RAM

## Quick Start

```bash
# Show theory only (no installation)
./manager.sh theory

# Install the complete lab with explanations
./manager.sh setup

# Interactive hands-on workshop (recommended!)
./manager.sh workshop

# Run DNS tests
./manager.sh test

# Interactive demo
./manager.sh demo
```

## Commands

| Command | Description |
|---------|-------------|
| `setup` | Install complete DNS lab with step-by-step explanations |
| `theory` | Show DNS theory only (no installation) |
| `workshop` | Interactive hands-on learning lab (10 lessons) |
| `status` | Show VM and service status |
| `info` | Show access information and configuration |
| `test` | Run DNS functionality tests |
| `demo` | Interactive DNS query demonstration |
| `shell <vm>` | Open shell in specified VM |
| `logs <vm>` | Show DNS server logs |
| `dig <name>` | Execute explained DNS query |
| `destroy` | Delete all lab VMs |

## What You'll Learn

1. **What is DNS** - The "phone book" of the internet
2. **DNS Resolution** - How queries travel from browser to answer
3. **Record Types** - A, AAAA, CNAME, MX, NS, PTR, TXT, SOA
4. **Zone Files** - Structure and syntax
5. **BIND9** - The most widely used DNS server
6. **Reverse DNS** - IP to hostname lookups
7. **Testing** - Using dig, nslookup, and host

## Project Structure

```
dns-server/
├── manager.sh              # Main CLI
├── config/
│   ├── network.env         # Network configuration
│   └── zones.env           # Zone configuration
└── scripts/
    ├── 00-theory.sh        # DNS theory (no install)
    ├── 01-check-prerequisites.sh
    ├── 02-create-dns-vm.sh
    ├── 03-configure-bind9.sh
    ├── 04-create-zones.sh
    ├── 05-create-client-test.sh
    ├── setup-all.sh        # Main orchestrator
    ├── workshop.sh         # Interactive learning lab
    ├── test-dns.sh
    ├── demo-dns.sh
    ├── explain-dig.sh
    └── teardown.sh
```

## Lab Architecture

```
┌─────────────────────────────────────────────────────┐
│                    Host Machine                     │
│                                                     │
│  ┌─────────────────┐      ┌─────────────────┐       │
│  │   dns-primary   │      │     client1     │       │
│  │   (BIND9 DNS)   │◄────►│  (Test Client)  │       │
│  │   10.4.27.10    │      │   10.4.27.20    │       │
│  └─────────────────┘      └─────────────────┘       │
│                                                     │
│  Zone: lab.local                                    │
│  Records: www, mail, ns1, client1, client2          │
└─────────────────────────────────────────────────────┘
```

## License

MIT
