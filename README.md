# 🌐 DNS Server Lab

An educational, interactive lab to learn how to configure a DNS server from scratch using **BIND9** and **Multipass**.

[![GitHub](https://img.shields.io/badge/GitHub-manzolo%2Fdns--lab-blue?logo=github)](https://github.com/manzolo/dns-lab)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

Every step of the build explains **what** it's doing and **why**, making it perfect for learning DNS concepts hands-on.
* theory
<img width="912" height="896" alt="immagine" src="https://github.com/user-attachments/assets/37da4cf6-6032-41e2-9243-b415f0563728" />

* setup
<img width="912" height="896" alt="immagine" src="https://github.com/user-attachments/assets/8f198c3a-7174-4e65-aac4-f02192542c46" />


## ✨ Features

- 🎓 **Step-by-step setup** - BIND9 installation and configuration from scratch.
- 📖 **Theory mode** - Learn concepts without installing anything.
- ⌨️ **Interactive workshop** - 10 hands-on lessons with real commands.
- 📂 **Zone management** - Learn Forward and Reverse DNS zones.
- 🧪 **Test suite** - Verify your setup with built-in tests.
- 🖥️ **Interactive demo** - Real-time DNS query exploration.
- 💻 **Helpful MOTD** - Custom welcome messages with useful commands in each VM.

## 🚀 Quick Start

### 1. Prerequisites

- [Multipass](https://multipass.run/install) installed
- Internet connection (for package downloads)
- ~2GB free disk space
- ~1GB free RAM

### 2. Installation

```bash
# Clone the repository
git clone https://github.com/manzolo/dns-lab.git
cd dns-lab

# Make the manager executable
chmod +x manager.sh
```

### 3. Usage

```bash
# Show theory only (no installation)
./manager.sh theory

# Install the complete lab with explanations (requires Multipass)
./manager.sh setup

# Interactive hands-on workshop (recommended!)
./manager.sh workshop

# Run DNS tests
./manager.sh test

# Interactive demo
./manager.sh demo
```

## 🛠️ Commands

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

## 💡 What You'll Learn

1. **What is DNS** - The "phone book" of the internet
2. **DNS Resolution** - How queries travel from browser to answer
3. **Record Types** - A, AAAA, CNAME, MX, NS, PTR, TXT, SOA
4. **Zone Files** - Structure and syntax
5. **BIND9** - The most widely used DNS server
6. **Reverse DNS** - IP to hostname lookups
7. **Testing** - Using dig, nslookup, and host

## 📂 Project Structure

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

## 🏗️ Lab Architecture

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

## 💻 Interactive Shell Access

Each VM includes a custom welcome message (MOTD) with helpful commands:

```bash
# Access DNS Server - shows config files locations and useful commands
multipass shell dns-primary

# Access Client - shows dig commands and DNS testing examples
multipass shell client1
```

**DNS Server MOTD includes:**
- Configuration file paths (`/etc/bind/...`)
- BIND9 management commands (`named-checkconf`, `rndc reload`, etc.)
- Example DNS queries to test

**Client MOTD includes:**
- Pre-configured dig commands with the DNS server IP
- Various record type queries (A, MX, NS, SOA)
- Quick test examples

## 📄 License

MIT - Developed by [manzolo](https://github.com/manzolo)
