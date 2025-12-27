#!/bin/bash
# Ultimate Bug Bounty Recon Script (Combined & Improved)
# Usage: ./ultimate_recon.sh example.com

DOMAIN=$1

if [ -z "$DOMAIN" ]; then
    echo "Usage: $0 <target-domain>"
    exit 1
fi

OUTPUT_DIR="${DOMAIN}-recon"
mkdir -p "$OUTPUT_DIR"/{whois,subdomains,live_urls,urls,vuln_scans,nmap,web_brute,osint}

echo "[*] Starting Ultimate Recon on: $DOMAIN"
echo "[*] Results will be saved in: $OUTPUT_DIR"

# ==================== 1. Basic Info (WHOIS + DNS) ====================
echo "[+] Gathering WHOIS & DNS Info..."
whois "$DOMAIN" > "$OUTPUT_DIR/whois/whois.txt"
dig "$DOMAIN" any +noall +answer > "$OUTPUT_DIR/whois/dns.txt"
dnsrecon -d "$DOMAIN" -n 8.8.8.8 -a > "$OUTPUT_DIR/whois/dnsrecon.txt" 2>/dev/null

# ==================== 2. Subdomain Enumeration ====================
echo "[+] Enumerating Subdomains..."
subfinder -d "$DOMAIN" -silent -o "$OUTPUT_DIR/subdomains/subfinder.txt"
assetfinder --subs-only "$DOMAIN" >> "$OUTPUT_DIR/subdomains/assetfinder.txt"
cat "$OUTPUT_DIR/subdomains/"*.txt | sort -u > "$OUTPUT_DIR/subdomains/all.txt"

# ==================== 3. Probing Live Hosts ====================
echo "[+] Probing Live Hosts with HTTPX..."
httpx -silent -l "$OUTPUT_DIR/subdomains/all.txt" -title -status-code -content-length -o "$OUTPUT_DIR/live_urls/live.txt"

# ==================== 4. Collecting URLs (Wayback + GAU) ====================
echo "[+] Collecting Historical & Indexed URLs..."
cat "$OUTPUT_DIR/live_urls/live.txt" | sed -E 's#https?://([^/]+).*#\1#' | sort -u > "$OUTPUT_DIR/live_urls/roots.txt"

# Run waybackurls & gau on root domains
while read -r root; do
    waybackurls "$root" >> "$OUTPUT_DIR/urls/wayback.txt"
    gau "$root" >> "$OUTPUT_DIR/urls/gau.txt"
done < "$OUTPUT_DIR/live_urls/roots.txt"

cat "$OUTPUT_DIR/urls/"{wayback,gau}.txt 2>/dev/null | sort -u > "$OUTPUT_DIR/urls/all_raw.txt"

# Filter out static files
echo "[+] Filtering out static assets..."
cat "$OUTPUT_DIR/urls/all_raw.txt" | egrep -iv '\.(gif|jpg|jpeg|png|css|js|woff|woff2|ttf|eot|svg|pdf|ico)$' | sort -u > "$OUTPUT_DIR/urls/clean_urls.txt"

# ==================== 5. GF Pattern Matching ====================
echo "[+] Extracting Potential Vulnerable Endpoints using GF..."
gf xss "$OUTPUT_DIR/urls/clean_urls.txt" > "$OUTPUT_DIR/vuln_scans/possible_xss.txt"
gf sqli "$OUTPUT_DIR/urls/clean_urls.txt" > "$OUTPUT_DIR/vuln_scans/possible_sqli.txt"
gf rce "$OUTPUT_DIR/urls/clean_urls.txt" > "$OUTPUT_DIR/vuln_scans/possible_rce.txt"
gf redirect "$OUTPUT_DIR/urls/clean_urls.txt" > "$OUTPUT_DIR/vuln_scans/possible_redirect.txt"
gf lfi "$OUTPUT_DIR/urls/clean_urls.txt" > "$OUTPUT_DIR/vuln_scans/possible_lfi.txt"

# ==================== 6. Targeted Vulnerability Scanning ====================

# XSS with Dalfox
if [ -s "$OUTPUT_DIR/vuln_scans/possible_xss.txt" ]; then
    echo "[+] Running Dalfox for XSS..."
    dalfox file "$OUTPUT_DIR/vuln_scans/possible_xss.txt" -o "$OUTPUT_DIR/vuln_scans/xss_results.txt"
    cat "$OUTPUT_DIR/vuln_scans/xss_results.txt" | notify -silent
else
    echo "[!] No potential XSS URLs found."
fi

# SQLi with SQLMap
if [ -s "$OUTPUT_DIR/vuln_scans/possible_sqli.txt" ]; then
    echo "[+] Running SQLMap..."
    sqlmap -m "$OUTPUT_DIR/vuln_scans/possible_sqli.txt" --batch --risk=3 --level=3 --output-dir="$OUTPUT_DIR/vuln_scans/sqlmap_results"
    find "$OUTPUT_DIR/vuln_scans/sqlmap_results" -type f -exec cat {} \; | notify -silent
else
    echo "[!] No potential SQLi URLs found."
fi

# RCE with Commix
if [ -s "$OUTPUT_DIR/vuln_scans/possible_rce.txt" ]; then
    echo "[+] Running Commix for Command Injection..."
    mkdir -p "$OUTPUT_DIR/vuln_scans/commix_results"
    while read -r url; do
        commix --url "$url" --batch --level=3 --output-dir="$OUTPUT_DIR/vuln_scans/commix_results" 2>/dev/null
    done < "$OUTPUT_DIR/vuln_scans/possible_rce.txt"
    cat "$OUTPUT_DIR/vuln_scans/commix_results"/* 2>/dev/null | notify -silent
else
    echo "[!] No potential RCE URLs found."
fi

# Open Redirect
if [ -s "$OUTPUT_DIR/vuln_scans/possible_redirect.txt" ]; then
    echo "[+] Running OpenRedireX..."
    openredirex -l "$OUTPUT_DIR/vuln_scans/possible_redirect.txt" -p ~/wordlists/openredirect_payloads.txt -o "$OUTPUT_DIR/vuln_scans/openredirect_results.txt" 2>/dev/null || true
    cat "$OUTPUT_DIR/vuln_scans/openredirect_results.txt" 2>/dev/null | notify -silent
else
    echo "[!] No potential Open Redirect URLs found."
fi

# ==================== 7. Broad Scanning with Nuclei ====================
if [ -s "$OUTPUT_DIR/urls/clean_urls.txt" ]; then
    echo "[+] Running Nuclei for Broad Vulnerability Scan..."
    nuclei -l "$OUTPUT_DIR/urls/clean_urls.txt" -t ~/nuclei-templates/ -severity high,critical,medium -o "$OUTPUT_DIR/vuln_scans/nuclei_results.txt" -silent
    cat "$OUTPUT_DIR/vuln_scans/nuclei_results.txt" | notify -silent
else
    echo "[!] No URLs to scan with Nuclei."
fi

# ==================== 8. Optional: Light Nmap & Directory Brute (Top 50 live) ====================
echo "[+] Running Quick Nmap on Live Hosts..."
cat "$OUTPUT_DIR/live_urls/live.txt" | sed -E 's#https?://([^/]+).*#\1#' | sort -u > "$OUTPUT_DIR/nmap/targets.txt"
nmap -iL "$OUTPUT_DIR/nmap/targets.txt" -sS -sV -T4 -Pn --top-ports 1000 -oN "$OUTPUT_DIR/nmap/quick_scan.txt"

# Optional: Directory brute on top 20 live hosts (less noisy)
echo "[+] Running Directory Brute on Top Live Hosts (optional)..."
head -20 "$OUTPUT_DIR/live_urls/live.txt" | while read url; do
    host=$(echo "$url" | sed -E 's#https?://([^/]+).*#\1#')
    dirsearch -u "$url" -e php,html,js,txt,json,bak,backup -t 30 --random-agent -o "$OUTPUT_DIR/web_brute/${host}.txt" --exclude-status=403,404
done

# ==================== 9. OSINT with theHarvester ====================
echo "[+] Running theHarvester for OSINT..."
theHarvester -d "$DOMAIN" -l 500 -b google,bing,linkedin -f "$OUTPUT_DIR/osint/theharvester.xml"

# ==================== Final Notification ====================
echo "✅ Ultimate Recon Completed for $DOMAIN!" | notify -silent
echo "📁 All results saved in: $(pwd)/$OUTPUT_DIR"

exit 0
