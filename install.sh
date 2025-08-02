#!/bin/bash

# HypeDiscover Installation Script
# This script installs and configures HypeDiscover

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║                HypeDiscover Installation                     ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo

# Check if running as root
if [[ $EUID -eq 0 ]]; then
    echo -e "${YELLOW}[WARNING]${NC} Running as root. Installation will proceed."
    echo
fi

# Make the main script executable
echo -e "${BLUE}[INFO]${NC} Setting up HypeDiscover..."
chmod +x hype_discover.sh

if [[ $? -eq 0 ]]; then
    echo -e "${GREEN}[SUCCESS]${NC} Made hype_discover.sh executable"
else
    echo -e "${RED}[ERROR]${NC} Failed to make script executable"
    exit 1
fi

# Check for dependencies
echo -e "${BLUE}[INFO]${NC} Checking dependencies..."

# Required dependencies
REQUIRED_DEPS=("ping" "arp" "bc")
MISSING_DEPS=()

for dep in "${REQUIRED_DEPS[@]}"; do
    if ! command -v "$dep" &> /dev/null; then
        MISSING_DEPS+=("$dep")
    fi
done

if [[ ${#MISSING_DEPS[@]} -gt 0 ]]; then
    echo -e "${YELLOW}[WARNING]${NC} Missing required dependencies: ${MISSING_DEPS[*]}"
    echo -e "${BLUE}[INFO]${NC} Please install the missing packages manually."
else
    echo -e "${GREEN}[SUCCESS]${NC} All required dependencies are available"
fi

# Check for optional dependencies
echo -e "${BLUE}[INFO]${NC} Checking optional dependencies..."

OPTIONAL_DEPS=("netdiscover" "nbtscan" "smbclient" "nmap" "snmpwalk" "hping3" "p0f" "dig" "host")
MISSING_OPTIONAL=()

for dep in "${OPTIONAL_DEPS[@]}"; do
    if command -v "$dep" &> /dev/null; then
        echo -e "${GREEN}[SUCCESS]${NC} $dep is available"
    else
        echo -e "${YELLOW}[WARNING]${NC} $dep is not installed"
        MISSING_OPTIONAL+=("$dep")
    fi
done

if [[ ${#MISSING_OPTIONAL[@]} -gt 0 ]]; then
    echo
    echo -e "${BLUE}[INFO]${NC} Installing missing optional dependencies..."
    echo -e "${BLUE}[INFO]${NC} This will install: ${MISSING_OPTIONAL[*]}"
    
    # Install missing dependencies
    if command -v apt-get &> /dev/null; then
        # Ubuntu/Debian/Kali
        sudo apt-get update
        sudo apt-get install -y netdiscover nbtscan smbclient nmap snmp hping3 p0f dnsutils
    elif command -v yum &> /dev/null; then
        # CentOS/RHEL
        sudo yum install -y netdiscover nbtscan samba-client nmap net-snmp hping3 p0f bind-utils
    else
        echo -e "${RED}[ERROR]${NC} Package manager not supported. Please install manually:"
        echo "  Ubuntu/Debian: sudo apt-get install netdiscover nbtscan smbclient nmap snmp hping3 p0f dnsutils"
        echo "  CentOS/RHEL: sudo yum install netdiscover nbtscan samba-client nmap net-snmp hping3 p0f bind-utils"
    fi
fi

# Create symlink for easy access
echo -e "${BLUE}[INFO]${NC} Creating symlink for easy access..."

# Check if /usr/local/bin is writable
if [[ -w /usr/local/bin ]] || [[ $EUID -eq 0 ]]; then
    if [[ $EUID -eq 0 ]]; then
        ln -sf "$(pwd)/hype_discover.sh" /usr/local/bin/hype_discover
        echo -e "${GREEN}[SUCCESS]${NC} Created symlink: /usr/local/bin/hype_discover"
    else
        echo -e "${YELLOW}[WARNING]${NC} Cannot create symlink without root privileges"
        echo -e "${BLUE}[INFO]${NC} You can run the script directly: ./hype_discover.sh"
    fi
else
    echo -e "${YELLOW}[WARNING]${NC} Cannot create symlink. /usr/local/bin is not writable"
    echo -e "${BLUE}[INFO]${NC} You can run the script directly: ./hype_discover.sh"
fi

# Test the script
echo -e "${BLUE}[INFO]${NC} Testing script syntax..."
if bash -n hype_discover.sh; then
    echo -e "${GREEN}[SUCCESS]${NC} Script syntax is valid"
else
    echo -e "${RED}[ERROR]${NC} Script has syntax errors"
    exit 1
fi

echo
echo -e "${GREEN}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║                    Installation Complete!                     ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════════════╝${NC}"
echo
echo -e "${BLUE}Usage:${NC}"
echo "  ./hype_discover.sh                    # Run directly"
if [[ $EUID -eq 0 ]]; then
    echo "  hype_discover                       # Run via symlink (if created)"
fi
echo
echo -e "${BLUE}For best results, run with sudo:${NC}"
echo "  sudo ./hype_discover.sh"
echo
echo -e "${BLUE}Documentation:${NC}"
echo "  README.md                              # Complete documentation"
echo
echo -e "${YELLOW}Happy Network Discovery!${NC} 🚀" 