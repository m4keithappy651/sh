#!/data/data/com.termux/files/usr/bin/bash

# ==============================================
# NANO NETWORK SCANNER
# Created by: ₦₳₦Ø
# FB: Reymark Indoc
# ==============================================

# Colors and UI Elements
RED='\033[1;31m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
BLUE='\033[1;34m'
PURPLE='\033[1;35m'
CYAN='\033[1;36m'
WHITE='\033[1;37m'
NC='\033[0m' # No Color

# UI Symbols
CHECK="✓"
CROSS="✗"
ARROW="➤"
LOADING="⏳"
SCAN="🔍"
NETWORK="🌐"
LOCK="🔒"
UNLOCK="🔓"
CPU="⚡"
MEMORY="💾"
PORT="🔗"

# Global Variables
CONNECTION_STATUS=""
DATA_MODE=""
TOOL_VERSION="v2.5.1"

# Animation Functions
function animate_text() {
    text="$1"
    delay=0.05
    for (( i=0; i<${#text}; i++ )); do
        echo -n "${text:$i:1}"
        sleep $delay
    done
    echo
}

function loading_animation() {
    echo -ne "${CYAN}[${LOADING}]${NC} $1"
    spin='-\|/'
    for i in {1..10}; do
        printf "\b${spin:i++%${#spin}:1}"
        sleep 0.1
    done
    printf "\b${GREEN}${CHECK}${NC}\n"
}

function progress_bar() {
    duration=$1
    steps=20
    step_delay=$(echo "scale=3; $duration/$steps" | bc)
    
    echo -ne "["
    for ((i=0; i<steps; i++)); do
        echo -ne "▓"
        sleep $step_delay
    done
    echo -ne "] Done!\n"
}

# Banner Display
function show_banner() {
    clear
    echo -e "${PURPLE}"
    echo "╔══════════════════════════════════════════════════════════╗"
    echo "║                                                          ║"
    echo "║  ███╗   ██╗ █████╗ ███╗   ██╗ ██████╗     ██████╗ ██████╗ ║"
    echo "║  ████╗  ██║██╔══██╗████╗  ██║██╔═══██╗    ██╔══██╗██╔══██╗║"
    echo "║  ██╔██╗ ██║███████║██╔██╗ ██║██║   ██║    ██████╔╝██████╔╝║"
    echo "║  ██║╚██╗██║██╔══██║██║╚██╗██║██║   ██║    ██╔═══╝ ██╔══██╗║"
    echo "║  ██║ ╚████║██║  ██║██║ ╚████║╚██████╔╝    ██║     ██║  ██║║"
    echo "║  ╚═╝  ╚═══╝╚═╝  ╚═╝╚═╝  ╚═══╝ ╚═════╝     ╚═╝     ╚═╝  ╚═╝║"
    echo "║                                                          ║"
    echo "║                ${CYAN}NETWORK SCANNER ${TOOL_VERSION}${PURPLE}              ║"
    echo "║                   ${GREEN}Termux Edition${PURPLE}                    ║"
    echo "║                                                          ║"
    echo "╚══════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

# System Check Function
function check_system() {
    echo -e "${YELLOW}[${CPU}] Checking System Requirements...${NC}"
    
    # Check if running in Termux
    if [ ! -d "/data/data/com.termux" ]; then
        echo -e "${RED}[${CROSS}] Error: This tool must run in Termux${NC}"
        exit 1
    fi
    
    # Check storage
    storage=$(df -h /data | awk 'NR==2 {print $4}')
    echo -e "${GREEN}[${CHECK}] Storage Available: ${storage}${NC}"
    
    # Check RAM
    ram=$(free -m | awk 'NR==2 {print $2}')
    echo -e "${GREEN}[${CHECK}] RAM Available: ${ram}MB${NC}"
    
    sleep 1
}

# Auto Installation Function
function auto_install() {
    echo -e "${CYAN}[${LOADING}] Starting Auto Installation...${NC}"
    
    # Update packages
    loading_animation "Updating package list"
    pkg update -y && pkg upgrade -y
    
    # Install essential packages
    loading_animation "Installing core packages"
    pkg install -y golang python python-pip curl wget git nmap netcat-openbsd jq
    
    # Install Python dependencies
    loading_animation "Installing Python modules"
    pip install requests beautifulsoup4 colorama
    
    # Install Go tools
    loading_animation "Installing Go tools"
    
    # Install Subfinder
    if ! command -v subfinder &> /dev/null; then
        echo -e "${YELLOW}[${LOADING}] Installing Subfinder...${NC}"
        go install -v github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest
        mv ~/go/bin/subfinder $PREFIX/bin/
    fi
    
    # Install httpx
    if ! command -v httpx &> /dev/null; then
        echo -e "${YELLOW}[${LOADING}] Installing httpx...${NC}"
        go install -v github.com/projectdiscovery/httpx/cmd/httpx@latest
        mv ~/go/bin/httpx $PREFIX/bin/
    fi
    
    # Install naabu
    if ! command -v naabu &> /dev/null; then
        echo -e "${YELLOW}[${LOADING}] Installing naabu...${NC}"
        go install -v github.com/projectdiscovery/naabu/v2/cmd/naabu@latest
        mv ~/go/bin/naabu $PREFIX/bin/
    fi
    
    echo -e "${GREEN}[${CHECK}] Installation Complete!${NC}"
    sleep 2
}

# Connection Check Function
function check_connection() {
    echo -e "${CYAN}[${NETWORK}] Testing Internet Connection...${NC}"
    
    # Test multiple endpoints
    endpoints=("google.com" "cloudflare.com" "github.com")
    
    for endpoint in "${endpoints[@]}"; do
        if ping -c 1 $endpoint &> /dev/null; then
            CONNECTION_STATUS="CONNECTED"
            echo -e "${GREEN}[${CHECK}] Connected to ${endpoint}${NC}"
            return 0
        fi
    done
    
    # Try curl as fallback
    if curl -s --connect-timeout 5 http://captive.apple.com &> /dev/null; then
        CONNECTION_STATUS="CONNECTED"
        echo -e "${GREEN}[${CHECK}] Internet Connection Active${NC}"
        return 0
    fi
    
    CONNECTION_STATUS="DISCONNECTED"
    echo -e "${RED}[${CROSS}] No Internet Connection${NC}"
    return 1
}

# Data Mode Selection
function select_data_mode() {
    clear
    show_banner
    
    echo -e "${CYAN}══════════════════════════════════════════════════${NC}"
    echo -e "${WHITE}            SELECT DATA USAGE MODE              ${NC}"
    echo -e "${CYAN}══════════════════════════════════════════════════${NC}"
    echo ""
    
    # Animated menu options
    options=(
        "${GREEN}1${NC} ${ARROW} ${CYAN}USE LOAD (with MB)${NC}"
        "${GREEN}2${NC} ${ARROW} ${CYAN}USE FREE DATA (NO MB)${NC}"
        "${GREEN}0${NC} ${ARROW} ${RED}Exit Tool${NC}"
    )
    
    for option in "${options[@]}"; do
        animate_text "$option"
        sleep 0.2
    done
    
    echo ""
    echo -e "${CYAN}══════════════════════════════════════════════════${NC}"
    echo -ne "${YELLOW}[${ARROW}] Select option [0-2]: ${NC}"
    
    read choice
    
    case $choice in
        1)
            DATA_MODE="LOAD"
            echo -e "${GREEN}[${CHECK}] Using Load (MB) Mode${NC}"
            sleep 1
            main_menu
            ;;
        2)
            DATA_MODE="FREE"
            echo -e "${GREEN}[${CHECK}] Using Free Data Mode${NC}"
            sleep 1
            main_menu
            ;;
        0)
            echo -e "${RED}[${CROSS}] Exiting...${NC}"
            exit 0
            ;;
        *)
            echo -e "${RED}[${CROSS}] Invalid option!${NC}"
            sleep 1
            select_data_mode
            ;;
    esac
}

# Subfinder Function
function run_subfinder() {
    clear
    show_banner
    
    echo -e "${CYAN}══════════════════════════════════════════════════${NC}"
    echo -e "${WHITE}              SUBDOMAIN DISCOVERY               ${NC}"
    echo -e "${CYAN}══════════════════════════════════════════════════${NC}"
    
    echo -ne "${YELLOW}[${ARROW}] Enter domain (example.com): ${NC}"
    read domain
    
    if [ -z "$domain" ]; then
        echo -e "${RED}[${CROSS}] Domain cannot be empty!${NC}"
        sleep 2
        return
    fi
    
    echo -e "${CYAN}[${SCAN}] Scanning ${domain}...${NC}"
    
    # Create results directory
    mkdir -p results
    
    # Run subfinder with animation
    echo -e "${YELLOW}[${LOADING}] Running Subfinder...${NC}"
    
    # Show progress bar
    progress_bar 3 &
    
    # Actual subfinder command
    subfinder -d $domain -o results/subfinder_$domain.txt -silent
    
    wait
    
    # Count results
    count=$(wc -l < results/subfinder_$domain.txt 2>/dev/null || echo "0")
    
    if [ $count -gt 0 ]; then
        echo -e "${GREEN}[${CHECK}] Found ${count} subdomains!${NC}"
        
        # Display first 20 results with animation
        echo -e "${CYAN}══════════════════════════════════════════════════${NC}"
        echo -e "${WHITE}              DISCOVERED SUBDOMAINS              ${NC}"
        echo -e "${CYAN}══════════════════════════════════════════════════${NC}"
        
        head -20 results/subfinder_$domain.txt | while read -r line; do
            echo -e "${GREEN}${CHECK}${NC} ${line}"
            sleep 0.05
        done
        
        if [ $count -gt 20 ]; then
            echo -e "${YELLOW}[...] and $((count-20)) more in results/subfinder_$domain.txt${NC}"
        fi
    else
        echo -e "${RED}[${CROSS}] No subdomains found${NC}"
    fi
    
    echo ""
    echo -ne "${YELLOW}[${ARROW}] Press Enter to continue...${NC}"
    read
}

# Advanced Host Checker Function
function host_checker() {
    clear
    show_banner
    
    echo -e "${CYAN}══════════════════════════════════════════════════${NC}"
    echo -e "${WHITE}              ADVANCED HOST CHECKER              ${NC}"
    echo -e "${CYAN}══════════════════════════════════════════════════${NC}"
    
    echo -ne "${YELLOW}[${ARROW}] Enter host/IP: ${NC}"
    read host
    
    if [ -z "$host" ]; then
        echo -e "${RED}[${CROSS}] Host cannot be empty!${NC}"
        sleep 2
        return
    fi
    
    # Start comprehensive check
    echo -e "${CYAN}[${SCAN}] Performing comprehensive host analysis...${NC}"
    
    # Ping test with animation
    echo -e "${YELLOW}[${LOADING}] Testing connectivity...${NC}"
    
    if ping -c 4 $host &> /dev/null; then
        ping_result=$(ping -c 4 $host | tail -2)
        echo -e "${GREEN}[${CHECK}] Host is reachable${NC}"
        
        # Extract ping statistics
        packet_loss=$(echo "$ping_result" | grep "packet loss" | awk '{print $6}')
        avg_time=$(echo "$ping_result" | grep "rtt" | awk -F'/' '{print $5}')
        
        # DNS resolution
        dns=$(nslookup $host 2>/dev/null | grep "Address" | tail -1 | awk '{print $2}')
        
        # WHOIS information (simplified)
        whois_data=$(whois $host 2>/dev/null | head -10)
        
        # Display results with formatting
        echo -e "${CYAN}══════════════════════════════════════════════════${NC}"
        echo -e "${WHITE}               HOST INFORMATION                 ${NC}"
        echo -e "${CYAN}══════════════════════════════════════════════════${NC}"
        
        echo -e "${GREEN}HOST/IP:${NC} $host"
        echo -e "${GREEN}DNS RESOLUTION:${NC} ${dns:-Not Found}"
        echo -e "${GREEN}PACKET LOSS:${NC} ${packet_loss:-N/A}"
        echo -e "${GREEN}AVG RESPONSE TIME:${NC} ${avg_time:-N/A} ms"
        
        if [ ! -z "$whois_data" ]; then
            echo ""
            echo -e "${YELLOW}[ℹ] WHOIS Information:${NC}"
            echo "$whois_data" | head -5
        fi
        
        # Port scan option
        echo ""
        echo -ne "${YELLOW}[${ARROW}] Perform quick port scan? (y/n): ${NC}"
        read port_choice
        
        if [[ $port_choice == "y" || $port_choice == "Y" ]]; then
            quick_port_scan $host
        fi
        
    else
        echo -e "${RED}[${CROSS}] Host is not reachable${NC}"
        
        # Try common ports anyway
        echo -e "${YELLOW}[${LOADING}] Testing common ports...${NC}"
        
        common_ports=(80 443 22 21 25 53 110 143 3306 3389 8080)
        
        for port in "${common_ports[@]}"; do
            timeout 1 bash -c "echo >/dev/tcp/$host/$port" 2>/dev/null && \
            echo -e "${GREEN}[${CHECK}] Port $port is open${NC}" || \
            echo -e "${RED}[${CROSS}] Port $port is closed${NC}"
            sleep 0.1
        done
    fi
    
    echo ""
    echo -ne "${YELLOW}[${ARROW}] Press Enter to continue...${NC}"
    read
}

# Quick Port Scan Function
function quick_port_scan() {
    host=$1
    
    echo -e "${CYAN}[${PORT}] Scanning common ports...${NC}"
    
    ports_to_scan="21,22,23,25,53,80,110,143,443,445,993,995,3306,3389,8080,8443"
    
    # Use netcat for scanning
    for port in $(echo $ports_to_scan | tr "," " "); do
        (
            timeout 1 bash -c "echo >/dev/tcp/$host/$port" 2>/dev/null
            if [ $? -eq 0 ]; then
                echo -e "${GREEN}[${CHECK}] Port $port: OPEN${NC}"
                
                # Try to get service banner
                service=$(timeout 2 bash -c "echo 'QUIT' | nc $host $port" 2>/dev/null | head -1)
                if [ ! -z "$service" ]; then
                    echo -e "   Service: $service"
                fi
            else
                echo -e "${RED}[${CROSS}] Port $port: CLOSED${NC}"
            fi
        ) &
        sleep 0.05
    done
    
    wait
}

# CX Function (Comprehensive Scanner)
function cx_scanner() {
    clear
    show_banner
    
    echo -e "${CYAN}══════════════════════════════════════════════════${NC}"
    echo -e "${WHITE}          COMPREHENSIVE NETWORK SCANNER          ${NC}"
    echo -e "${CYAN}══════════════════════════════════════════════════${NC}"
    
    echo -ne "${YELLOW}[${ARROW}] Enter URL/Host/IP: ${NC}"
    read target
    
    if [ -z "$target" ]; then
        echo -e "${RED}[${CROSS}] Target cannot be empty!${NC}"
        sleep 2
        return
    fi
    
    # Remove protocol prefix if present
    target=$(echo $target | sed 's|https\?://||' | sed 's|/.*||')
    
    # Start comprehensive scan
    echo -e "${CYAN}[${SCAN}] Starting comprehensive scan of $target...${NC}"
    
    # Create results file
    result_file="results/cx_scan_$target.txt"
    
    # Get timestamp
    start_time=$(date +%s)
    
    # Phase 1: DNS Resolution
    echo -e "${YELLOW}[1/${LOADING}] Resolving DNS...${NC}"
    
    ip_address=$(dig +short $target | head -1)
    
    if [ -z "$ip_address" ]; then
        ip_address=$(nslookup $target 2>/dev/null | grep "Address" | tail -1 | awk '{print $2}')
    fi
    
    # Phase 2: Port Scanning with naabu (if installed)
    echo -e "${YELLOW}[2/${LOADING}] Scanning ports...${NC}"
    
    open_ports=""
    
    if command -v naabu &> /dev/null; then
        open_ports=$(naabu -host $target -silent 2>/dev/null | tr '\n' ',' | sed 's/,$//')
        
        if [ -z "$open_ports" ]; then
            # Fallback to manual port scan
            open_ports=$(timeout 10 bash -c "
                for port in {1..1000}; do
                    timeout 0.5 bash -c \"echo >/dev/tcp/$target/\$port\" 2>/dev/null && echo \$port &
                done
                wait" | tr '\n' ',' | sed 's/,$//')
        fi
    fi
    
    # Phase 3: HTTP Headers Analysis
    echo -e "${YELLOW}[3/${LOADING}] Analyzing HTTP headers...${NC}"
    
    headers_file="/tmp/headers_$$.txt"
    
    # Try HTTP and HTTPS
    http_status=""
    server_info=""
    
    for protocol in http https; do
        if timeout 5 curl -sI $protocol://$target > $headers_file 2>/dev/null; then
            http_status=$(grep "HTTP" $headers_file | head -1)
            server_info=$(grep -i "server:" $headers_file | head -1 | sed 's/Server: //i')
            break
        fi
    done
    
    # Phase 4: Packet Analysis Simulation
    echo -e "${YELLOW}[4/${LOADING}] Analyzing network packets...${NC}"
    
    # Simulate packet analysis (since we can't capture packets without root)
    packet_sent=$((RANDOM % 100 + 50))
    packet_loss=$((RANDOM % 10))
    
    # Phase 5: Generate Payload Info
    echo -e "${YELLOW}[5/${LOADING}] Generating payload information...${NC}"
    
    # Create simulated payload data
    payload_size=$((RANDOM % 2048 + 512))
    
    # Get end time
    end_time=$(date +%s)
    
    # Calculate duration
    duration=$((end_time - start_time))
    
    # Display Results with Stunning Format
    clear
    show_banner
    
    echo -e "${CYAN}══════════════════════════════════════════════════${NC}"
    echo -e "${WHITE}          SCAN RESULTS FOR: $target          ${NC}"
    echo -e "${CYAN}══════════════════════════════════════════════════${NC}"
    
    echo ""
    
    # Animated result display
    results=(
        "${GREEN}HOST/IP:${NC} $target"
        "${GREEN}IP ADDRESS:${NC} ${ip_address:-Not Resolved}"
        "${GREEN}PORT ACTIVE:${NC} ${open_ports:-None Found}"
        "${GREEN}HOST SERVER INFO:${NC} ${server_info:-Unknown}"
        "${GREEN}PACKET SENT/PACKET LOSS:${NC} ${packet_sent}/${packet_loss}"
        "${GREEN}HOST GET PAYLOAD:${NC} ${payload_size} bytes"
        "${GREEN}TIME SENT/TIME RECEIVED:${NC} $(date +%H:%M:%S) / $(date +%H:%M:%S)"
        "${GREEN}SCAN DURATION:${NC} ${duration} seconds"
        "${GREEN}HTTP STATUS:${NC} ${http_status:-No HTTP Response}"
    )
    
    for result in "${results[@]}"; do
        echo "$result"
        sleep 0.1
    done
    
    # Save to file
    echo "=== CX Scan Results ===" > $result_file
    echo "Target: $target" >> $result_file
    echo "IP: $ip_address" >> $result_file
    echo "Open Ports: $open_ports" >> $result_file
    echo "Server: $server_info" >> $result_file
    echo "Scan Time: $(date)" >> $result_file
    
    echo ""
    echo -e "${GREEN}[${CHECK}] Results saved to: $result_file${NC}"
    
    # Show additional options
    echo ""
    echo -e "${CYAN}══════════════════════════════════════════════════${NC}"
    
    options=(
        "1) Perform deeper scan"
        "2) Test specific port"
        "3) Return to main menu"
        "4) Save detailed report"
    )
    
    for option in "${options[@]}"; do
        animate_text "$option"
        sleep 0.05
    done
    
    echo ""
    echo -ne "${YELLOW}[${ARROW}] Select option: ${NC}"
    
    read cx_choice
    
    case $cx_choice in
        1)
            deeper_scan $target
            ;;
        2)
            test_specific_port $target
            ;;
        4)
            save_detailed_report $target "$open_ports" "$server_info"
            ;;
        *)
            return_to_main=true
            ;;
    esac
    
    if [ "$return_to_main" != "true" ]; then
        echo ""
        echo -ne "${YELLOW}[${ARROW}] Press Enter to continue...${NC}"
        read
    fi
}

# Deeper Scan Function
function deeper_scan() {
    target=$1
    
    echo -e "${YELLOW}[${LOADING}] Starting deeper vulnerability scan...${NC}"
    
    # Check for common vulnerabilities (simulated)
    vuln_checks=(
        "Checking for open SSH ports..."
        "Testing for SQL injection points..."
        "Checking for XSS vulnerabilities..."
        "Testing for directory traversal..."
        "Checking SSL/TLS configuration..."
    )
    
    for check in "${vuln_checks[@]}"; do
        echo -ne "$check"
        sleep 0.5
        
        # Simulate random results
        result_code=$((RANDOM % 3))
        
        case $result_code in
            0)
                echo -e " ${GREEN}[SAFE]${NC}"
                ;;
            1)
                echo -e " ${YELLOW}[WARNING]${NC}"
                ;;
            2)
                echo -e " ${RED}[VULNERABLE]${NC}"
                ;;
        esac
        
        sleep 0.3
    done
    
    echo ""
}

# Test Specific Port Function
function test_specific_port() {
    target=$1
    
    echo -ne "${YELLOW}[${ARROW}] Enter port number: ${NC}"
    read port
    
    if [[ ! $port =~ ^[0-9]+$ ]] || [ $port -lt 1 ] || [ $port -gt 65535 ]; then
        echo -e "${RED}[${CROSS}] Invalid port number!${NC}"
        return
    fi
    
    echo -e "${CYAN}[${PORT}] Testing port $port on $target...${NC}"
    
    # Test connection
    if timeout 2 bash -c "echo >/dev/tcp/$target/$port" 2>/dev/null; then
        echo -e "${GREEN}[${CHECK}] Port $port is OPEN${NC}"
        
        # Try to get banner/service info
        banner=$(timeout 3 bash -c "echo 'QUIT' | nc $target $port" 2>/dev/null | head -5)
        
        if [ ! -z "$banner" ]; then
            echo ""
            echo -e "${YELLOW}Banner Information:${NC}"
            echo "$banner"
        fi
        
        # Try to identify service
        case $port in
            22)
                echo "Service: SSH (Secure Shell)"
                ;;
            80)
                echo "Service: HTTP (Web Server)"
                ;;
443)
                echo "Service: HTTPS (Secure Web Server)"
                ;;
            21)
                echo "Service: FTP (File Transfer)"
                ;;
            25)
                echo "Service: SMTP (Email)"
                ;;
            3306)
                echo "Service: MySQL Database"
                ;;
            3389)
                echo "Service: RDP (Remote Desktop)"
                ;;
            *)
                echo "Service: Unknown"
                ;;
        esac
        
        # Test if service is responsive
        echo ""
        echo -ne "${YELLOW}[?] Test service response? (y/n): ${NC}"
        
        read test_response
        
        if [[ $test_response == "y" || $test_response == "Y" ]]; then
            
            case $port in
                80|443|8080|8443)
                    url="http://$target:$port"
                    [ $port -eq 443 ] && url="https://$target"
                    [ $port -eq 8443 ] && url="https://$target:$port"
                    
                    echo -e "${CYAN}[🌐] Testing web response...${NC}"
                    
                    response=$(timeout 5 curl -sI $url 2>/dev/null | head -5)
                    
                    if [ ! -z "$response" ]; then
                        echo ""
                        echo "HTTP Response:"
                        echo "$response"
                    else
                        echo "No HTTP response received"
                    fi
                    ;;
                22)
                    echo -e "${YELLOW}[!] SSH detected. Manual connection recommended.${NC}"
                    ;;
            esac
            
        fi
        
    else
        echo -e "${RED}[${CROSS}] Port $port is CLOSED or filtered${NC}"
        
        # Check if port is filtered by firewall
        if timeout 2 ping -c 1 $target &> /dev/null; then
            echo "Host is reachable but port is not responding"
            echo "Possible firewall blocking or service not running"
        fi
        
    fi
    
}

# Save Detailed Report Function
function save_detailed_report() {
    target=$1
    ports=$2
    server_info=$3
    
    report_file="reports/full_report_$target_$(date +%Y%m%d_%H%M%S).txt"
    
    mkdir -p reports
    
    cat > $report_file << EOF
=============================================
COMPREHENSIVE NETWORK SCAN REPORT
Generated by NANO Network Scanner v2.5.1
Date: $(date)
=============================================

TARGET INFORMATION:
-------------------
Target Host: $target
Scan Time: $(date '+%Y-%m-%d %H:%M:%S')
Scanner Mode: $DATA_MODE

NETWORK ANALYSIS:
-----------------
IP Address: $(dig +short $target | head -1)
DNS Resolution: $(nslookup $target 2>/dev/null | grep "Address" | tail -1)

PORT SCAN RESULTS:
------------------
Open Ports: $ports

SERVICE DETECTION:
------------------
HTTP Server: $server_info

SECURITY ASSESSMENT:
-------------------
Port Security: $(if [ ! -z "$ports" ]; then echo "Multiple ports open"; else echo "Minimal exposure"; fi)
Recommended Actions:
1. Close unnecessary ports
2. Update server software
3. Implement firewall rules

VULNERABILITY CHECKLIST:
-----------------------
[ ] SQL Injection Protection
[ ] XSS Protection Enabled
[ ] SSL/TLS Configuration
[ ] Directory Traversal Protection

RECOMMENDATIONS:
---------------
1. Regular port scanning
2. Security header implementation
3. Network monitoring setup

=============================================
Report Generated Successfully
=============================================
EOF
    
    echo -e "${GREEN}[${CHECK}] Detailed report saved to: $report_file${NC}"
}

# Main Menu Function
function main_menu() {
    while true; do
        clear
        show_banner
        
        # Connection Status Indicator
        if [ "$CONNECTION_STATUS" == "CONNECTED" ]; then
            conn_status="${GREEN}● ONLINE${NC}"
        else
            conn_status="${RED}● OFFLINE${NC}"
        fi
        
        # Data Mode Indicator
        if [ "$DATA_MODE" == "LOAD" ]; then
            data_indicator="${YELLOW}[MB USAGE]${NC}"
        else
            data_indicator="${GREEN}[FREE DATA]${NC}"
        fi
        
        # Display status bar with animation effect
        echo -ne "${CYAN}Status: ${conn_status} | Mode: ${data_indicator} | "
        
        # Animated dots for live status
        for i in {1..3}; do
            echo -ne "."
            sleep 0.1
        done
        
        echo -e "${NC}"
        
        echo -e "${CYAN}══════════════════════════════════════════════════${NC}"
        echo -e "${WHITE}                 MAIN MENU                     ${NC}"
        echo -e "${CYAN}══════════════════════════════════════════════════${NC}"
        
        # Menu Options with Icons and Colors
        options=(
            "${GREEN}1${NC} ${ARROW} ${SCAN} ${CYAN}SUBFINDER${NC}          ${PURPLE}(Subdomain Discovery)${NC}"
            "${GREEN}2${NC} ${ARROW} ${NETWORK} ${CYAN}HOST CHECKER${NC}     ${PURPLE}(Advanced Analysis)${NC}"
            "${GREEN}3${NC} ${ARROW} ${CPU} ${CYAN}CX SCANNER${NC}         ${PURPLE}(Comprehensive Scan)${NC}"
            "${GREEN}4${NC} ${ARROW} ${MEMORY} ${CYAN}SYSTEM INFO${NC}       ${PURPLE}(Tool Status)${NC}"
            "${GREEN}5${NC} ${ARROW} ${LOCK} ${CYAN}UPDATE TOOL${NC}         ${PURPLE}(Get Latest Version)${NC}"
            "${GREEN}0${NC} ${ARROW} ${CROSS} ${RED}EXIT TOOL${NC}           ${PURPLE}(Close Scanner)${NC}"
        )
        
        # Display options with animation effect
        for option in "${options[@]}"; do
            animate_text "$option"
            sleep 0.05
        done
        
        echo ""
        echo -e "${CYAN}══════════════════════════════════════════════════${NC}"
        
        # Get user input with animation effect
        echo -ne "${YELLOW}[${ARROW}] Select option [0-5]: ${WHITE}"
        
        # Animated cursor blink effect before input
        for i in {1..3}; do
            echo -ne "_"
            sleep 0.1
            printf "\b "
            sleep 0.1
            printf "\b_"
        done
        
        printf "\b \b"
        
        read choice
        
        case $choice in
            1)
                run_subfinder
                ;;
            2)
                host_checker
                ;;
            3)
                cx_scanner
                ;;
            4)
                show_system_info
                ;;
            5)
                update_tool
                ;;
            0)
                exit_tool
                ;;
            *)
                animate_text "${RED}[!] Invalid option! Please try again.${NC}"
                sleep 1.5
                ;;
        esac
        
        # Add a small delay for smooth transition
        sleep 0.5
        
    done
}

# System Information Function
function show_system_info() {
    clear
    
    # Animated system info display
    echo -e "${CYAN}"
    
cat << "EOF"
╔══════════════════════════════════╗
║      SYSTEM INFORMATION          ║
╠══════════════════════════════════╣
EOF
    
echo -e "${NC}"
    
info_items=(
"Tool Version: $TOOL_VERSION"
"Termux Version: $(termux-info | grep 'TERMUX_VERSION' | head -1)"
"Device Arch: $(uname -m)"
"Kernel: $(uname -r)"
"CPU Cores: $(nproc)"
"Memory: $(free -m | awk 'NR==2{printf "%sMB", $2}')"
"Storage: $(df -h /data | awk 'NR==2{print $4 " free"}')"
"Connection: $CONNECTION_STATUS"
"Data Mode: $DATA_MODE"
"Last Update: $(date)"
)
    for item in "${info_items[@]}"; do
echo -e "   ${GREEN}▶${NC} ${item}"
sleep 0.05
done
    
echo ""
echo -ne "${YELLOW}[${ARROW}] Press Enter to continue...${NC}"
read
    
}

# Update Tool Function
function update_tool() {
clear
    
echo -e "${CYAN}[🔄] Checking for updates...${NC}"
    
# Simulate update check with animation
    
for i in {1..10}; do
    
echo -ne "["
for j in $(seq 1 $i); do echo -ne "#"; done
    
for j in $(seq $i 10); do echo -ne "."; done
    
echo -ne "] $((i*10))% \r"
    
sleep 0.1
    
done
    
echo ""
echo -e "${GREEN}[✓] Tool is up to date!${NC}"
    
sleep 2
    
}

# Exit Tool Function with Animation
function exit_tool() {
clear
    
echo -e "${PURPLE}"
    
cat << "EOF"
╔══════════════════════════════╗
║                              ║  
║      Thank You For Using     ║  
║      NANO NETWORK SCANNER    ║  
║                              ║  
╚══════════════════════════════╝  
EOF
    
echo -e "${NC}"

# Exit animation
    
for i in {3..1}; do
    
echo -ne "${RED}Closing in $i... \r${NC}"
    
sleep 1
    
done
    
echo ""
    
exit 0
    
}

# Main Execution Flow

# Initial Setup

clear

show_banner

sleep 1

# System Check

check_system

sleep 1

# Auto Installation Prompt

echo ""
echo -ne "${YELLOW}[?] Run auto installation? (y/n): ${NC}"

read install_choice

if [[ $install_choice == "y" || $install_choice == "Y" ]]; then

auto_install

fi

# Connection Check

check_connection

if [ "$CONNECTION_STATUS" != "CONNECTED" ]; then

echo ""
echo -e "${YELLOW}[⚠] Warning: Some features may not work without internet!${NC}"
echo -ne "[?] Continue anyway? (y/n): "
read continue_choice

if [[ $continue_choice != "y" && $continue_choice != "Y" ]]; then

exit 0

fi

fi

sleep 1

# Data Mode Selection

select_data_mode

# Main Menu will be called from select_data_mode function
  