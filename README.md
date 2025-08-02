# HypeDiscover - Advanced Network Device Discovery Tool

A powerful bash-based network device discovery tool that combines ping sweeps, ARP table scanning, netdiscover integration, and advanced hostname/OS detection to find and identify devices on your network.

## Features

- **Interactive Network Configuration**: Input network IP and subnet mask with validation
- **Simple IP Range Input**: Support for IP ranges like `192.168.0.100:192.168.0.200`
- **Ping Sweep with Progress**: Comprehensive ping sweep with real-time progress indicator
- **ARP Table Scanning**: Automatically resolves MAC addresses for discovered devices
- **Advanced Hostname Detection**: 8 different methods for hostname resolution
- **Advanced OS Detection**: 10 different methods for operating system identification
- **Netdiscover Integration**: Direct integration with netdiscover for vendor/hostname info
- **Vendor Detection**: MAC address vendor lookup with fallback methods
- **Colorful Output**: Beautiful colored terminal output for better readability
- **Progress Tracking**: Real-time status updates during scanning
- **Comprehensive Summary**: Detailed summary of discovered devices
- **Multiple Input Formats**: Support for both subnet and IP range scanning

## Requirements

### System Requirements
- Linux/Unix system
- Bash shell
- Root privileges (recommended for better results)

### Dependencies
- `ping` - For ping sweeps
- `arp` - For ARP table scanning
- `bc` - For binary calculations
- `netdiscover` - For vendor/hostname detection
- `nbtscan` - For NetBIOS name resolution
- `smbclient` - For SMB hostname detection
- `nmap` - For advanced OS fingerprinting
- `snmp` - For SNMP system description
- `hping3` - For TCP analysis
- `p0f` - For passive OS fingerprinting
- `dnsutils` - For enhanced DNS tools (dig, host)

## Installation

1. **Clone or download the script**:
   ```bash
   # Make the script executable
   chmod +x hype_discover.sh
   ```

2. **Install all dependencies** (recommended for best results):
   ```bash
   # Install all dependencies (Ubuntu/Debian/Kali)
   sudo apt-get install netdiscover nbtscan smbclient nmap snmp hping3 p0f dnsutils
   
   # Install all dependencies (CentOS/RHEL)
   sudo yum install netdiscover nbtscan samba-client nmap net-snmp hping3 p0f bind-utils
   ```

## Usage

### Basic Usage
```bash
# Run the script
./hype_discover.sh

# Or with sudo for better results
sudo ./hype_discover.sh
```

### Interactive Input
The script will prompt you for:
1. **Input Format Choice**: Choose between subnet or IP range format
2. **Network Configuration**: 
   - **Subnet Mode**: Network IP (e.g., `192.168.1.0`) and subnet mask (e.g., `24`)
   - **Range Mode**: IP range (e.g., `192.168.0.100:192.168.0.200`)

### Example Session
```
╔══════════════════════════════════════════════════════════════╗
║                    HypeDiscover v1.0                        ║
║              Network Device Discovery Tool                   ║
╚══════════════════════════════════════════════════════════════╝

[SUCCESS] All required dependencies are available.
══════════════════════════════════════════════════════════════
                    NETWORK CONFIGURATION                     
══════════════════════════════════════════════════════════════
Choose input format:
1. Network/Subnet (e.g., 192.168.1.0/24)
2. IP Range (e.g., 192.168.0.100:192.168.0.200)

Enter your choice (1 or 2): 2
Enter IP range (e.g., 192.168.0.100:192.168.0.200): 192.168.0.100:192.168.0.200
[SUCCESS] IP range configured: 192.168.0.100 to 192.168.0.200
[INFO] Total IPs in range: 101
```

## How It Works

### 1. Network Configuration
- Validates IP address format and subnet mask
- Supports both subnet and IP range input formats
- Calculates total IPs in the range

### 2. Ping Sweep with Progress
- Performs ping sweep across the entire network range
- Shows real-time progress indicator (e.g., "Loading 15/100 (15%)")
- Uses optimized timeouts for faster scanning
- Tracks discovered active hosts

### 3. ARP Table Scanning
- Queries ARP table for MAC addresses
- Forces ARP resolution for better results
- Displays IP and MAC address pairs
- Shows resolution status

### 4. Advanced Hostname Detection (8 Methods)
- DNS Reverse Lookup
- NetBIOS Name Resolution
- SMB Hostname Detection
- Netdiscover Integration
- Direct Netdiscover Query
- Vendor as Hostname
- Dig Command
- Host Command

### 5. Advanced OS Detection (10 Methods)
- TTL Analysis
- Vendor-based OS Detection
- Android Detection
- Windows Detection
- Nmap OS Fingerprinting
- Service Banner Grabbing
- SNMP System Description
- P0f Fingerprinting
- Hping3 Analysis
- SMB Port Detection

### 6. Netdiscover Integration
- Direct integration with netdiscover for vendor/hostname info
- Captures vendor information as hostnames
- Provides additional device information
- Gracefully handles missing netdiscover

### 7. Comprehensive Summary
- Displays detailed 5-column table with hostname and OS info
- Lists all discovered devices with vendor information
- Shows network statistics

## Output Format

The tool provides colorful, well-formatted output including:

- **Status Messages**: Color-coded info, success, warning, and error messages
- **Progress Indicators**: Real-time progress updates (e.g., "Loading 15/100 (15%)")
- **Detailed Device Table**: 5-column table showing IP, MAC, Hostname, Vendor, and OS
- **Comprehensive Summary**: Final summary with statistics and tips

## Example Output

```
══════════════════════════════════════════════════════════════
                        PING SWEEP                           
══════════════════════════════════════════════════════════════
[INFO] Starting ping sweep on IP range: 192.168.0.100 to 192.168.0.200

Loading 15/101 (15%)
[+] Host 192.168.0.117 is UP
Loading 45/101 (45%)
[+] Host 192.168.0.128 is UP
Loading 100/101 (99%)
[SUCCESS] Ping sweep completed. Found 7 active hosts.

══════════════════════════════════════════════════════════════
                        ARP TABLE SCAN                       
══════════════════════════════════════════════════════════════
[INFO] Scanning ARP table for discovered devices...

Discovered Devices:
┌─────────────────────┬─────────────────────┬─────────────────────┬─────────────────────┬─────────────────────┐
│ IP Address          │ MAC Address         │ Hostname            │ Vendor              │ Operating System    │
├─────────────────────┼─────────────────────┼─────────────────────┼─────────────────────┼─────────────────────┤
│ 192.168.0.117       │ b4:0f:3b:0a:e0:e0  │ Tenda Technology    │ Tenda Technology    │ Network Device      │
│ 192.168.0.128       │ ac:50:de:3d:8e:ef  │ CLOUD NETWORK      │ CLOUD NETWORK       │ Android             │
│ 192.168.0.185       │ 20:9b:e6:3f:db:65  │ HUAWEI TECHNOLOGIES│ HUAWEI TECHNOLOGIES │ Android             │
└─────────────────────┴─────────────────────┴─────────────────────┴─────────────────────┴─────────────────────┘
```

## Advanced Features

### Hostname Detection Methods
1. **DNS Reverse Lookup** - Standard DNS resolution
2. **NetBIOS Name Resolution** - Windows network names
3. **SMB Hostname** - Windows/Samba hostname detection
4. **Netdiscover Integration** - Direct netdiscover hostname capture
5. **Direct Netdiscover Query** - Runs netdiscover for each IP
6. **Vendor as Hostname** - Uses netdiscover vendor info as hostname
7. **Dig Command** - Alternative DNS lookup
8. **Host Command** - Another DNS method

### OS Detection Methods
1. **TTL Analysis** - Quick OS detection based on ping TTL values
2. **Vendor-based OS Detection** - Uses netdiscover vendor info to refine OS
3. **Android Detection** - Specific Android patterns and vendor names
4. **Windows Detection** - SMB port scanning for Windows devices
5. **Nmap OS Fingerprinting** - Aggressive OS fingerprinting
6. **Service Banner Grabbing** - SSH/HTTP service detection
7. **SNMP System Description** - Network device information
8. **P0f Fingerprinting** - Passive OS fingerprinting
9. **Hping3 Analysis** - TCP flag analysis
10. **SMB Port Detection** - Windows-specific port scanning

### Customization
You can modify the script to:
- Change ping timeout values
- Add additional discovery methods
- Customize output format
- Add export functionality
- Modify hostname detection methods
- Adjust OS detection algorithms

### Future Enhancements
Planned features for future versions:
- Port scanning integration
- Device fingerprinting
- Network topology mapping
- Export to various formats (CSV, JSON, XML)
- Web interface
- Scheduled scanning
- Vulnerability assessment
- Device classification (Router/PC/Phone/IoT)

## Troubleshooting

### Common Issues

1. **Permission Denied**
   ```bash
   # Solution: Run with sudo
   sudo ./hype_discover.sh
   ```

2. **Missing Dependencies**
   ```bash
   # Install required packages
   sudo apt-get install bc netdiscover
   ```

3. **No Devices Found**
   - Check your network configuration
   - Ensure you're on the correct network
   - Try running with sudo for better results

4. **Slow Scanning**
   - The script uses 1-second timeouts for reliability
   - For faster scanning, modify the timeout values in the script

## Security Considerations

- This tool is for legitimate network administration and security testing
- Only use on networks you own or have permission to scan
- Some networks may block ping requests
- Always follow your organization's security policies

## Contributing

Contributions are welcome! Please feel free to:
- Report bugs
- Suggest new features
- Submit pull requests
- Improve documentation

## License

This project is open source and available under the MIT License.

## Version History

- **v1.0**: Initial release with basic ping sweep, ARP scanning, and netdiscover integration
- **v1.1**: Added IP range support, progress indicators, and enhanced hostname/OS detection
- **v1.2**: Advanced hostname detection (8 methods) and OS detection (10 methods)
- **v1.3**: Direct netdiscover integration, vendor-based OS detection, and comprehensive dependency management

---

**Happy Network Discovery!** 🚀 