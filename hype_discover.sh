#!/bin/bash

# HypeDiscover - Advanced Network Device Discovery Tool
# Author: dhype7 from NYX Team
# Version: 1.3

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Global variables
NETWORK_IP=""
SUBNET_MASK=""
END_IP=""
TOTAL_IPS=0
INPUT_MODE=""
DISCOVERED_DEVICES=()

# Function to print banner
print_banner() {
    echo -e "${CYAN}"
    echo "╔══════════════════════════════════════════════════════════════╗"
    echo "║                    HypeDiscover v1.3                        ║"
    echo "║              Advanced Network Device Discovery Tool          ║"
    echo "╚══════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

# Function to print status messages
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to validate IP address format
validate_ip() {
    local ip=$1
    if [[ $ip =~ ^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$ ]]; then
        IFS='.' read -r -a ip_parts <<< "$ip"
        for part in "${ip_parts[@]}"; do
            if [[ $part -lt 0 || $part -gt 255 ]]; then
                return 1
            fi
        done
        return 0
    fi
    return 1
}

# Function to validate subnet mask
validate_subnet() {
    local subnet=$1
    if [[ $subnet =~ ^[0-9]+$ ]] && [[ $subnet -ge 0 && $subnet -le 32 ]]; then
        return 0
    fi
    return 1
}

# Function to validate IP range format
validate_ip_range() {
    local range=$1
    if [[ $range =~ ^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}:[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$ ]]; then
        IFS=':' read -r start_ip end_ip <<< "$range"
        if validate_ip "$start_ip" && validate_ip "$end_ip"; then
            return 0
        fi
    fi
    return 1
}

# Function to calculate IP range from start and end IPs
calculate_ip_range_from_range() {
    local start_ip=$1
    local end_ip=$2
    
    # Convert IPs to integers for comparison
    local start_int=$(ip_to_int "$start_ip")
    local end_int=$(ip_to_int "$end_ip")
    
    if [[ $start_int -gt $end_int ]]; then
        # Swap if start is greater than end
        local temp=$start_int
        start_int=$end_int
        end_int=$temp
    fi
    
    # Calculate number of IPs
    local total_ips=$((end_int - start_int + 1))
    
    echo "$start_ip:$end_ip:$total_ips"
}

# Function to convert IP to integer
ip_to_int() {
    local ip=$1
    IFS='.' read -r -a parts <<< "$ip"
    echo $(( (parts[0] << 24) + (parts[1] << 16) + (parts[2] << 8) + parts[3] ))
}

# Function to convert integer to IP
int_to_ip() {
    local int=$1
    echo $(( (int >> 24) & 255 )).$(( (int >> 16) & 255 )).$(( (int >> 8) & 255 )).$(( int & 255 ))
}

# Function to get network information
get_network_info() {
    echo -e "${PURPLE}══════════════════════════════════════════════════════════════${NC}"
    echo -e "${PURPLE}                    NETWORK CONFIGURATION                     ${NC}"
    echo -e "${PURPLE}══════════════════════════════════════════════════════════════${NC}"
    
    echo -e "${CYAN}Choose input format:${NC}"
    echo "1. Network/Subnet (e.g., 192.168.1.0/24)"
    echo "2. IP Range (e.g., 192.168.0.100:192.168.0.200)"
    echo
    
    while true; do
        echo -n "Enter your choice (1 or 2): "
        read -r choice
        
        case $choice in
            1)
                # Traditional network/subnet format
                while true; do
                    echo -n "Enter network IP address (e.g., 192.168.1.0): "
                    read -r NETWORK_IP
                    
                    if validate_ip "$NETWORK_IP"; then
                        break
                    else
                        print_error "Invalid IP address format. Please try again."
                    fi
                done
                
                while true; do
                    echo -n "Enter subnet mask (e.g., 24 for /24): "
                    read -r SUBNET_MASK
                    
                    if validate_subnet "$SUBNET_MASK"; then
                        break
                    else
                        print_error "Invalid subnet mask. Please enter a number between 0-32."
                    fi
                done
                
                # Calculate total number of IPs in the range
                TOTAL_IPS=$((2**(32-SUBNET_MASK)))
                INPUT_MODE="subnet"
                
                print_success "Network configured: $NETWORK_IP/$SUBNET_MASK"
                print_status "Total IPs in range: $TOTAL_IPS"
                break
                ;;
            2)
                # IP range format
                while true; do
                    echo -n "Enter IP range (e.g., 192.168.0.100:192.168.0.200): "
                    read -r ip_range
                    
                    if validate_ip_range "$ip_range"; then
                        IFS=':' read -r start_ip end_ip <<< "$ip_range"
                        
                        # Calculate range details
                        local range_info=$(calculate_ip_range_from_range "$start_ip" "$end_ip")
                        IFS=':' read -r final_start final_end total_ips <<< "$range_info"
                        
                        NETWORK_IP="$final_start"
                        END_IP="$final_end"
                        TOTAL_IPS=$total_ips
                        INPUT_MODE="range"
                        
                        print_success "IP range configured: $final_start to $final_end"
                        print_status "Total IPs in range: $TOTAL_IPS"
                        break
                    else
                        print_error "Invalid IP range format. Use format: 192.168.0.100:192.168.0.200"
                    fi
                done
                break
                ;;
            *)
                print_error "Invalid choice. Please enter 1 or 2."
                ;;
        esac
    done
}

# Function to calculate IP range
calculate_ip_range() {
    local base_ip=$1
    local subnet=$2
    
    # Convert IP to binary
    IFS='.' read -r -a ip_parts <<< "$base_ip"
    local binary_ip=""
    
    for part in "${ip_parts[@]}"; do
        binary_ip+=$(printf "%08d" $(echo "obase=2; $part" | bc))
    done
    
    # Calculate network address
    local network_bits=${binary_ip:0:subnet}
    local host_bits=$((32-subnet))
    local network_binary="${network_bits}$(printf '%0*d' $host_bits 0)"
    
    # Convert back to decimal
    local start_ip=""
    for i in {0..3}; do
        local octet_binary=${network_binary:$((i*8)):8}
        local octet_decimal=$((2#$octet_binary))
        start_ip+="$octet_decimal"
        [[ $i -lt 3 ]] && start_ip+="."
    done
    
    echo "$start_ip"
}

# Function to ping sweep
ping_sweep() {
    echo -e "${PURPLE}══════════════════════════════════════════════════════════════${NC}"
    echo -e "${PURPLE}                        PING SWEEP                           ${NC}"
    echo -e "${PURPLE}══════════════════════════════════════════════════════════════${NC}"
    
    if [[ "$INPUT_MODE" == "subnet" ]]; then
        # Traditional subnet mode
        local network_start=$(calculate_ip_range "$NETWORK_IP" "$SUBNET_MASK")
        print_status "Starting ping sweep on network: $network_start/$SUBNET_MASK"
        
        # Get the first IP in the range
        IFS='.' read -r -a start_parts <<< "$network_start"
        local first_ip="${start_parts[0]}.${start_parts[1]}.${start_parts[2]}.$((start_parts[3]+1))"
        local last_ip=$(get_last_ip "$network_start" "$SUBNET_MASK")
        
        print_status "Scanning IP range from $first_ip to $last_ip"
        
        # Create temporary file for results
        local temp_file=$(mktemp)
        local discovered_count=0
        local total_hosts=$((TOTAL_IPS-2))
        local current_progress=0
        
        # Ping sweep with timeout and progress indicator
        for i in $(seq 1 $total_hosts); do
            local current_ip=$(get_ip_at_offset "$network_start" "$i")
            current_progress=$i
            
            # Calculate percentage
            local percentage=$((current_progress * 100 / total_hosts))
            
            # Show progress on the same line
            printf "\r${YELLOW}Loading ${current_progress}/${total_hosts} (${percentage}%%)${NC}"
            
            # Ping with timeout and background processing
            if ping -c 1 -W 2 "$current_ip" >/dev/null 2>&1; then
                # Move to next line and show discovered host
                printf "\n${GREEN}[+]${NC} Host $current_ip is UP\n"
                echo "$current_ip" >> "$temp_file"
                ((discovered_count++))
                # Show progress again after discovery
                printf "\r${YELLOW}Loading ${current_progress}/${total_hosts} (${percentage}%%)${NC}"
            fi
        done
        
        # Clear the progress line and move to next line
        printf "\n"
        
        # Read discovered IPs into array
        if [[ -f "$temp_file" ]]; then
            mapfile -t DISCOVERED_DEVICES < "$temp_file"
            rm "$temp_file"
        fi
        
        print_success "Ping sweep completed. Found $discovered_count active hosts."
        
    else
        # IP range mode
        print_status "Starting ping sweep on IP range: $NETWORK_IP to $END_IP"
        
        # Create temporary file for results
        local temp_file=$(mktemp)
        local discovered_count=0
        local current_progress=0
        
        # Convert start and end IPs to integers
        local start_int=$(ip_to_int "$NETWORK_IP")
        local end_int=$(ip_to_int "$END_IP")
        
        # Ping sweep with timeout and progress indicator
        for ((i=start_int; i<=end_int; i++)); do
            local current_ip=$(int_to_ip $i)
            current_progress=$((i - start_int + 1))
            
            # Calculate percentage
            local percentage=$((current_progress * 100 / TOTAL_IPS))
            
            # Show progress on the same line
            printf "\r${YELLOW}Loading ${current_progress}/${TOTAL_IPS} (${percentage}%%)${NC}"
            
            # Ping with timeout and background processing
            if ping -c 1 -W 2 "$current_ip" >/dev/null 2>&1; then
                # Move to next line and show discovered host
                printf "\n${GREEN}[+]${NC} Host $current_ip is UP\n"
                echo "$current_ip" >> "$temp_file"
                ((discovered_count++))
                # Show progress again after discovery
                printf "\r${YELLOW}Loading ${current_progress}/${TOTAL_IPS} (${percentage}%%)${NC}"
            fi
        done
        
        # Clear the progress line and move to next line
        printf "\n"
        
        # Read discovered IPs into array
        if [[ -f "$temp_file" ]]; then
            mapfile -t DISCOVERED_DEVICES < "$temp_file"
            rm "$temp_file"
        fi
        
        print_success "Ping sweep completed. Found $discovered_count active hosts."
    fi
    
    echo
}

# Function to get IP at specific offset
get_ip_at_offset() {
    local base_ip=$1
    local offset=$2
    
    IFS='.' read -r -a parts <<< "$base_ip"
    local last_octet=$((parts[3] + offset))
    
    # Handle overflow
    if [[ $last_octet -gt 255 ]]; then
        local third_octet=$((parts[2] + (last_octet / 256)))
        last_octet=$((last_octet % 256))
        
        if [[ $third_octet -gt 255 ]]; then
            local second_octet=$((parts[1] + (third_octet / 256)))
            third_octet=$((third_octet % 256))
            
            if [[ $second_octet -gt 255 ]]; then
                local first_octet=$((parts[0] + (second_octet / 256)))
                second_octet=$((second_octet % 256))
                echo "$first_octet.$second_octet.$third_octet.$last_octet"
            else
                echo "$first_octet.$second_octet.$third_octet.$last_octet"
            fi
        else
            echo "${parts[0]}.${parts[1]}.$third_octet.$last_octet"
        fi
    else
        echo "${parts[0]}.${parts[1]}.${parts[2]}.$last_octet"
    fi
}

# Function to get last IP in range
get_last_ip() {
    local base_ip=$1
    local subnet=$2
    local total_hosts=$((2**(32-subnet)))
    get_ip_at_offset "$base_ip" $((total_hosts-1))
}

# Function to scan ARP table
scan_arp_table() {
    echo -e "${PURPLE}══════════════════════════════════════════════════════════════${NC}"
    echo -e "${PURPLE}                        ARP TABLE SCAN                       ${NC}"
    echo -e "${PURPLE}══════════════════════════════════════════════════════════════${NC}"
    
    print_status "Scanning ARP table for discovered devices..."
    
    # Clear ARP table entries for discovered IPs to force fresh resolution
    print_status "Clearing ARP cache for discovered hosts..."
    for ip in "${DISCOVERED_DEVICES[@]}"; do
        sudo ip neigh del "$ip" 2>/dev/null || true
    done
    
    echo
    
    if [[ ${#DISCOVERED_DEVICES[@]} -eq 0 ]]; then
        print_warning "No devices discovered in ping sweep. Skipping ARP scan."
        return
    fi
    
    echo -e "${CYAN}Discovered Devices:${NC}"
    echo "┌─────────────────────┬─────────────────────┬─────────────────────┐"
    echo "│ IP Address          │ MAC Address         │ Status              │"
    echo "├─────────────────────┼─────────────────────┼─────────────────────┤"
    
            for ip in "${DISCOVERED_DEVICES[@]}"; do
            # Force ARP resolution by sending a ping to each discovered IP
            ping -c 1 -W 2 "$ip" >/dev/null 2>&1
            
            # Wait a moment for ARP table to update
            sleep 0.5
            
            # Get MAC address from ARP table
            local mac_address=$(arp -n | grep "$ip" | awk '{print $3}')
            
            if [[ -n "$mac_address" && "$mac_address" != "<incomplete>" ]]; then
                echo -e "│ ${GREEN}$ip${NC} │ ${YELLOW}$mac_address${NC} │ ${GREEN}RESOLVED${NC}        │"
            else
                # Try alternative method using ip neigh
                local alt_mac=$(ip neigh show | grep "$ip" | awk '{print $5}')
                if [[ -n "$alt_mac" && "$alt_mac" != "FAILED" ]]; then
                    echo -e "│ ${GREEN}$ip${NC} │ ${YELLOW}$alt_mac${NC} │ ${GREEN}RESOLVED${NC}        │"
                else
                    # Try one more ping with longer timeout
                    ping -c 2 -W 3 "$ip" >/dev/null 2>&1
                    sleep 1
                    local final_mac=$(arp -n | grep "$ip" | awk '{print $3}')
                    if [[ -n "$final_mac" && "$final_mac" != "<incomplete>" ]]; then
                        echo -e "│ ${GREEN}$ip${NC} │ ${YELLOW}$final_mac${NC} │ ${GREEN}RESOLVED${NC}        │"
                    else
                        echo -e "│ ${GREEN}$ip${NC} │ ${RED}<incomplete>${NC}    │ ${YELLOW}NO MAC${NC}          │"
                    fi
                fi
            fi
        done
    
    echo "└─────────────────────┴─────────────────────┴─────────────────────┘"
    echo
}

# Function to run netdiscover (if available)
run_netdiscover() {
    echo -e "${PURPLE}══════════════════════════════════════════════════════════════${NC}"
    echo -e "${PURPLE}                      NETDISCOVER SCAN                       ${NC}"
    echo -e "${PURPLE}══════════════════════════════════════════════════════════════${NC}"
    
    # Check if netdiscover is installed
    if ! command -v netdiscover &> /dev/null; then
        print_warning "netdiscover is not installed. Skipping netdiscover scan."
        print_status "To install netdiscover: sudo apt-get install netdiscover"
        return
    fi
    
    print_status "Running netdiscover scan..."
    echo
    
    # Determine the network interface to use
    local interface="eth0"
    if [[ -n "$DEFAULT_INTERFACE" ]]; then
        interface="$DEFAULT_INTERFACE"
    else
        # Auto-detect the default interface
        interface=$(ip route | grep default | awk '{print $5}' | head -1)
        if [[ -z "$interface" ]]; then
            interface="eth0"
        fi
    fi
    
    print_status "Using interface: $interface"
    
    # Create temporary file to store netdiscover results
    local netdiscover_results="/tmp/netdiscover_results.txt"
    > "$netdiscover_results"  # Clear the file
    
    if [[ "$INPUT_MODE" == "subnet" ]]; then
        # Run netdiscover in active mode for subnet scanning
        print_status "Running active netdiscover scan..."
        netdiscover -i "$interface" -r "$NETWORK_IP/$SUBNET_MASK" -t 2 -c 3 > "$netdiscover_results" 2>/dev/null
    else
        # For IP range, we need to run netdiscover differently
        print_status "Running netdiscover scan on discovered hosts..."
        
        # Create a temporary file with discovered IPs
        local temp_file=$(mktemp)
        for ip in "${DISCOVERED_DEVICES[@]}"; do
            echo "$ip" >> "$temp_file"
        done
        
        # Run netdiscover on specific IPs
        if [[ -s "$temp_file" ]]; then
            print_status "Probing discovered hosts with netdiscover..."
            while read -r ip; do
                netdiscover -i "$interface" -r "$ip/32" -t 1 -c 2 2>/dev/null | grep -E "(IP|MAC)" >> "$netdiscover_results" || true
            done < "$temp_file"
        fi
        
        rm "$temp_file"
    fi
    
    echo
    
            # Additional host information gathering
        if [[ ${#DISCOVERED_DEVICES[@]} -gt 0 ]]; then
            echo
        
        echo -e "${CYAN}Detailed Host Information:${NC}"
        echo "┌─────────────────────┬─────────────────────┬─────────────────────┬─────────────────────┬─────────────────────┐"
        echo "│ IP Address          │ MAC Address         │ Hostname            │ Vendor              │ Operating System    │"
        echo "├─────────────────────┼─────────────────────┼─────────────────────┼─────────────────────┼─────────────────────┤"
        
        for ip in "${DISCOVERED_DEVICES[@]}"; do
            # Get MAC address
            local mac_address=$(arp -n | grep "$ip" | awk '{print $3}')
            if [[ "$mac_address" == "<incomplete>" ]]; then
                mac_address=$(ip neigh show | grep "$ip" | awk '{print $5}')
                if [[ "$mac_address" == "FAILED" ]]; then
                    mac_address="<incomplete>"
                fi
            fi
            
            # Try to get hostname using multiple methods
            local hostname="<unknown>"
            
            # Method 1: DNS Reverse Lookup (improved)
            local dns_hostname=$(nslookup "$ip" 2>/dev/null | grep "name =" | awk '{print $4}' | sed 's/\.$//')
            if [[ -n "$dns_hostname" && "$dns_hostname" != "can't find" && "$dns_hostname" != "NXDOMAIN" ]]; then
                hostname="$dns_hostname"
            fi
            
            # Method 2: NetBIOS Name (if nbtscan is available)
            if command -v nbtscan &> /dev/null && [[ "$hostname" == "<unknown>" ]]; then
                local nbtscan_result=$(timeout 5 nbtscan -q "$ip" 2>/dev/null | grep -v "Starting" | head -1)
                if [[ -n "$nbtscan_result" ]]; then
                    local nbtscan_hostname=$(echo "$nbtscan_result" | awk '{print $1}')
                    if [[ -n "$nbtscan_hostname" && "$nbtscan_hostname" != "<unknown>" && "$nbtscan_hostname" != "WORKGROUP" ]]; then
                        hostname="$nbtscan_hostname"
                    fi
                fi
            fi
            
            # Method 3: SMB Hostname (if smbclient is available)
            if command -v smbclient &> /dev/null && [[ "$hostname" == "<unknown>" ]]; then
                local smb_result=$(timeout 3 smbclient -L "//$ip" -U "" -N 2>/dev/null | grep "Server" | head -1)
                if [[ -n "$smb_result" ]]; then
                    local smb_hostname=$(echo "$smb_result" | awk '{print $2}')
                    if [[ -n "$smb_hostname" && "$smb_hostname" != "<unknown>" ]]; then
                        hostname="$smb_hostname"
                    fi
                fi
            fi
            
            # Method 4: Try to get hostname from netdiscover results
            if [[ "$hostname" == "<unknown>" ]]; then
                # Check if we have netdiscover results for this IP
                local netdiscover_hostname=$(grep "$ip" /tmp/netdiscover_results.txt 2>/dev/null | awk '{print $2}')
                if [[ -n "$netdiscover_hostname" && "$netdiscover_hostname" != "<unknown>" && "$netdiscover_hostname" != "Unknown" && "$netdiscover_hostname" != "?" ]]; then
                    hostname="$netdiscover_hostname"
                fi
            fi
            
            # If hostname is still "?", set it to "<unknown>"
            if [[ "$hostname" == "?" ]]; then
                hostname="<unknown>"
            fi
            
            # Method 5: Run netdiscover directly for this IP to get hostname
            if [[ "$hostname" == "<unknown>" ]]; then
                local netdiscover_output=$(timeout 10 netdiscover -i "$interface" -r "$ip/32" -t 1 -c 2 2>/dev/null)
                if [[ -n "$netdiscover_output" ]]; then
                    # Extract hostname from netdiscover output (last column)
                    local direct_hostname=$(echo "$netdiscover_output" | grep "$ip" | awk '{print $NF}' | head -1)
                    if [[ -n "$direct_hostname" && "$direct_hostname" != "<unknown>" && "$direct_hostname" != "Unknown" ]]; then
                        hostname="$direct_hostname"
                    fi
                fi
            fi
            
            # Method 5: Try dig for reverse DNS
            if [[ "$hostname" == "<unknown>" ]]; then
                local dig_hostname=$(dig +short -x "$ip" 2>/dev/null | head -1 | sed 's/\.$//')
                if [[ -n "$dig_hostname" && "$dig_hostname" != "NXDOMAIN" ]]; then
                    hostname="$dig_hostname"
                fi
            fi
            
            # Method 6: Try host command
            if [[ "$hostname" == "<unknown>" ]]; then
                local host_result=$(host "$ip" 2>/dev/null | grep "domain name" | awk '{print $5}' | sed 's/\.$//')
                if [[ -n "$host_result" && "$host_result" != "NXDOMAIN" ]]; then
                    hostname="$host_result"
                fi
            fi
            
            # Method 7: Try to get hostname from ARP table with hostname
            if [[ "$hostname" == "<unknown>" ]]; then
                local arp_hostname=$(arp -a | grep "$ip" | awk '{print $1}' | head -1)
                if [[ -n "$arp_hostname" && "$arp_hostname" != "*" ]]; then
                    hostname="$arp_hostname"
                fi
            fi
            
            # Try to get vendor info from MAC (if available)
            local vendor="<unknown>"
            if [[ "$mac_address" != "<incomplete>" && "$mac_address" != "FAILED" && -n "$mac_address" ]]; then
                # Extract OUI (first 6 characters of MAC)
                local oui=$(echo "$mac_address" | cut -d: -f1-3 | tr ':' '-')
                
                # Check if MAC vendor file exists and is readable
                if [[ -r "/usr/share/nmap/nmap-mac-prefixes" ]]; then
                    # Look up vendor and only get the first match, exclude header lines
                    vendor=$(grep -i "^$oui" /usr/share/nmap/nmap-mac-prefixes 2>/dev/null | grep -v "^#" | head -1 | cut -f2 || echo "<unknown>")
                    # If vendor is still empty or just whitespace, set to unknown
                    if [[ -z "$vendor" || "$vendor" =~ ^[[:space:]]*$ ]]; then
                        vendor="<unknown>"
                    fi
                fi
                
                # If vendor lookup failed, try netdiscover for vendor info
                if [[ "$vendor" == "<unknown>" ]]; then
                    local netdiscover_vendor=$(timeout 5 netdiscover -i "$interface" -r "$ip/32" -t 1 -c 1 2>/dev/null | grep "$ip" | awk '{print $NF}' | head -1)
                    if [[ -n "$netdiscover_vendor" && "$netdiscover_vendor" != "<unknown>" && "$netdiscover_vendor" != "Unknown" && "$netdiscover_vendor" != "vendor" && "$netdiscover_vendor" != "?" ]]; then
                        vendor="$netdiscover_vendor"
                    fi
                fi
            fi
            
            # Method 6: Try to get hostname from netdiscover vendor info (after vendor is determined)
            if [[ "$hostname" == "<unknown>" ]]; then
                # Use the vendor info we already got as hostname if it's meaningful
                if [[ "$vendor" != "<unknown>" && "$vendor" != "Unknown" && "$vendor" != "vendor" && "$vendor" != "?" ]]; then
                    # Use vendor name as hostname if it's not a generic term
                    hostname="$vendor"
                fi
            fi
            
            # Try to detect OS using multiple methods
            local os_info="<unknown>"
            
            # Method 1: TTL Analysis (improved OS detection)
            local ttl=$(ping -c 1 -W 2 "$ip" 2>/dev/null | grep "ttl=" | awk '{print $6}' | cut -d= -f2)
            if [[ -n "$ttl" ]]; then
                case $ttl in
                    32|64) 
                        # TTL 64 could be Linux, Android, or other devices
                        # We'll refine this with additional detection methods
                        os_info="Unknown OS" 
                        ;;
                    128) os_info="Windows" ;;
                    255) os_info="Network Device" ;;
                    *) os_info="Unknown OS" ;;
                esac
            fi
            
            # Method 2: Nmap OS Detection (if available)
            if command -v nmap &> /dev/null && [[ "$os_info" == "Unknown OS" ]]; then
                local nmap_os=$(timeout 10 nmap -O --osscan-guess "$ip" 2>/dev/null | grep "OS details" | head -1 | sed 's/OS details: //')
                if [[ -n "$nmap_os" ]]; then
                    os_info="$nmap_os"
                fi
            fi
            
            # Method 3: Service Banner Grabbing
            if [[ "$os_info" == "Unknown OS" ]]; then
                # Try SSH banner
                local ssh_banner=$(timeout 3 nc -w 2 "$ip" 22 2>/dev/null | head -1)
                if [[ -n "$ssh_banner" ]]; then
                    if echo "$ssh_banner" | grep -q "SSH"; then
                        os_info="SSH Server"
                    fi
                else
                    # Try HTTP banner
                    local http_banner=$(timeout 3 nc -w 2 "$ip" 80 2>/dev/null | head -1)
                    if [[ -n "$http_banner" ]]; then
                        if echo "$http_banner" | grep -q "HTTP"; then
                            os_info="Web Server"
                        fi
                    fi
                fi
            fi
            
            # Method 4: SNMP System Description (if available)
            if command -v snmpwalk &> /dev/null && [[ "$os_info" == "Unknown OS" ]]; then
                local snmp_os=$(timeout 5 snmpwalk -v1 -c public "$ip" system.sysDescr.0 2>/dev/null | head -1 | sed 's/.*STRING: //')
                if [[ -n "$snmp_os" ]]; then
                    os_info="$snmp_os"
                fi
            fi
            
            # Method 5: Android Detection (common Android TTL patterns)
            if [[ "$os_info" == "Unknown OS" ]]; then
                # Android devices often have specific TTL patterns
                if [[ "$ttl" == "64" ]]; then
                    # Check if it might be Android (mobile devices often use Linux kernel)
                    local android_indicators=$(ping -c 1 -W 2 "$ip" 2>/dev/null | grep -i "android\|mobile\|phone" || true)
                    if [[ -n "$android_indicators" ]]; then
                        os_info="Android"
                    fi
                fi
            fi
            
            # Method 6: Refine OS detection for TTL 64 devices
            if [[ "$os_info" == "Unknown OS" && "$ttl" == "64" ]]; then
                # Try to determine if it's Android, Linux, or other device
                # Check vendor info from netdiscover
                local vendor_info=$(timeout 5 netdiscover -i "$interface" -r "$ip/32" -t 1 -c 1 2>/dev/null | grep "$ip" | awk '{print $NF}' | head -1)
                if [[ -n "$vendor_info" ]]; then
                    # Check for mobile device indicators in vendor name
                    if echo "$vendor_info" | grep -qi "android\|mobile\|phone\|samsung\|huawei\|xiaomi\|oneplus\|google\|apple\|cloud"; then
                        os_info="Android"
                    elif echo "$vendor_info" | grep -qi "router\|gateway\|modem\|network\|tenda\|tp-link\|d-link"; then
                        os_info="Network Device"
                    elif echo "$vendor_info" | grep -qi "windows\|microsoft\|dell\|hp\|lenovo"; then
                        os_info="Windows"
                    else
                        # If no specific indicators, assume Linux/Unix
                        os_info="Linux/Unix"
                    fi
                else
                    # If no vendor info, assume Linux/Unix for TTL 64
                    os_info="Linux/Unix"
                fi
            fi
            
            # Method 7: Try to detect OS using nmap with different options
            if command -v nmap &> /dev/null && [[ "$os_info" == "Unknown OS" ]]; then
                # Try aggressive OS detection
                local nmap_os_aggressive=$(timeout 15 nmap -O --osscan-guess --max-retries 1 "$ip" 2>/dev/null | grep "OS details" | head -1 | sed 's/OS details: //')
                if [[ -n "$nmap_os_aggressive" ]]; then
                    os_info="$nmap_os_aggressive"
                fi
            fi
            
            # Method 8: Windows-specific detection (only if we have strong indicators)
            if [[ "$os_info" == "Linux/Unix" ]]; then
                # Only check for Windows if we have other indicators
                local windows_indicators=$(timeout 5 nmap -sS -p 445,139 "$ip" 2>/dev/null | grep -E "(445|139)" | head -1)
                if [[ -n "$windows_indicators" ]]; then
                    # Additional check: look for Windows-specific vendor info
                    local vendor_info=$(timeout 5 netdiscover -i "$interface" -r "$ip/32" -t 1 -c 1 2>/dev/null | grep "$ip" | awk '{print $NF}' | head -1)
                    if [[ -n "$vendor_info" ]]; then
                        if echo "$vendor_info" | grep -qi "microsoft\|windows\|dell\|hp\|lenovo"; then
                            os_info="Windows"
                        fi
                    fi
                fi
            fi
            
            # Method 9: Try to detect OS using p0f (if available)
            if command -v p0f &> /dev/null && [[ "$os_info" == "Unknown OS" ]]; then
                local p0f_result=$(timeout 5 p0f -i "$interface" -s /tmp/p0f.sock 2>/dev/null & sleep 2; echo "GET / HTTP/1.0" | nc "$ip" 80 2>/dev/null; p0f -s /tmp/p0f.sock -r 2>/dev/null | grep "$ip" | head -1)
                if [[ -n "$p0f_result" ]]; then
                    os_info="$p0f_result"
                fi
            fi
            
            # Method 10: Try to detect OS using hping3 (if available)
            if command -v hping3 &> /dev/null && [[ "$os_info" == "Unknown OS" ]]; then
                local hping_result=$(timeout 5 hping3 -S -p 80 -c 1 "$ip" 2>/dev/null | grep "flags=" | head -1)
                if [[ -n "$hping_result" ]]; then
                    # Analyze TCP flags for OS fingerprinting
                    if echo "$hping_result" | grep -q "W"; then
                        os_info="Windows"
                    elif echo "$hping_result" | grep -q "U"; then
                        os_info="Linux/Unix"
                    fi
                fi
            fi
            
            # Truncate long OS strings to fit in table
            local truncated_os=$(echo "$os_info" | cut -c1-19)
            
            # Display in table format with proper formatting
            printf "│ %-19s │ %-19s │ %-19s │ %-19s │ %-19s │\n" "$ip" "$mac_address" "$hostname" "$vendor" "$truncated_os"
        done
        
        echo "└─────────────────────┴─────────────────────┴─────────────────────┴─────────────────────┴─────────────────────┘"
        echo
    fi
}

# Function to display summary
display_summary() {
    echo -e "${PURPLE}══════════════════════════════════════════════════════════════${NC}"
    echo -e "${PURPLE}                        SCAN SUMMARY                         ${NC}"
    echo -e "${PURPLE}══════════════════════════════════════════════════════════════${NC}"
    
    print_success "Network Discovery Complete!"
    echo
    echo -e "${CYAN}Network Information:${NC}"
    
    if [[ "$INPUT_MODE" == "subnet" ]]; then
        echo "  • Network: $NETWORK_IP/$SUBNET_MASK"
    else
        echo "  • IP Range: $NETWORK_IP to $END_IP"
    fi
    
    echo "  • Total IPs: $TOTAL_IPS"
    echo "  • Discovered hosts: ${#DISCOVERED_DEVICES[@]}"
    echo
    
    if [[ ${#DISCOVERED_DEVICES[@]} -gt 0 ]]; then
        echo -e "${CYAN}Active Hosts:${NC}"
        for ip in "${DISCOVERED_DEVICES[@]}"; do
            echo "  • $ip"
        done
    fi
    echo
}

# Function to check dependencies
check_dependencies() {
    local missing_deps=()
    
    # Check for required commands
    local required_commands=("ping" "arp" "bc")
    
    for cmd in "${required_commands[@]}"; do
        if ! command -v "$cmd" &> /dev/null; then
            missing_deps+=("$cmd")
        fi
    done
    
    if [[ ${#missing_deps[@]} -gt 0 ]]; then
        print_error "Missing required dependencies: ${missing_deps[*]}"
        print_status "Please install the missing packages and try again."
        exit 1
    fi
    
    print_success "All required dependencies are available."
    
    # Check for optional dependencies that improve detection
    local optional_deps=("nbtscan" "smbclient" "nmap" "snmpwalk")
    local missing_optional=()
    
    for cmd in "${optional_deps[@]}"; do
        if ! command -v "$cmd" &> /dev/null; then
            missing_optional+=("$cmd")
        fi
    done
    
    if [[ ${#missing_optional[@]} -gt 0 ]]; then
        print_warning "Optional dependencies missing: ${missing_optional[*]}"
        print_status "For better hostname and OS detection, install:"
        print_status "  sudo apt-get install nbtscan smbclient nmap snmp hping3 p0f"
        print_status "  sudo apt-get install dnsutils"  # for dig and host commands
    fi
}

# Main function
main() {
    print_banner
    
    # Check dependencies
    check_dependencies
    
    # Get network information
    get_network_info
    
    # Perform ping sweep
    ping_sweep
    
    # Scan ARP table
    scan_arp_table
    
    # Run netdiscover (if available)
    run_netdiscover
    
    # Display summary
    display_summary
    
    print_success "HypeDiscover scan completed successfully!"
    
    # Show tips for better results
    echo
    echo -e "${CYAN}Tips for better detection:${NC}"
    echo "  • Install additional tools: sudo apt-get install nbtscan smbclient nmap snmp hping3 p0f dnsutils"
    echo "  • Run with sudo for better results"
    echo "  • Some networks may block certain detection methods"
    echo "  • Try different network ranges for better coverage"
}

# Check if script is run with root privileges
if [[ $EUID -ne 0 ]]; then
    print_warning "This script may require root privileges for some operations."
    print_status "Consider running with sudo for better results."
    echo
fi

# Run main function
main 