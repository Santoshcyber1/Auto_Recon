# 🚀 Ultimate Bug Bounty Recon Script

A powerful, automated reconnaissance framework designed for bug bounty hunters and penetration testers.
This script combines subdomain enumeration, live host discovery, URL mining, vulnerability scanning, OSINT, and network analysis into a single efficient workflow.

🎯 Goal: Reduce manual effort, increase coverage, and prioritize high-impact vulnerabilities.

✨ Features
🔍 Recon & Enumeration

Subdomain discovery using Subfinder and Assetfinder

Live host validation with HTTPX

Historical URL collection via Waybackurls and GAU

🧪 Vulnerability Discovery

Pattern-based endpoint filtering using GF

Automated scanning for:

XSS → Dalfox

SQL Injection → SQLMap

RCE / Command Injection → Commix

Open Redirect → OpenRedireX

Broad vulnerability & CVE scanning using Nuclei

🌐 Network & Application Testing

Lightweight Nmap port scanning

Targeted directory brute-forcing using Dirsearch

🕵️ OSINT & Intelligence

Email, subdomain & host discovery via theHarvester

WHOIS and DNS reconnaissance

🔔 Automation & Alerts

Optional real-time notifications using Notify

Organized output directories for clean analysis

🛠️ Tech Stack / Tools Used
Category	Tools
Subdomains	Subfinder, Assetfinder
Live Hosts	HTTPX
URLs	Waybackurls, GAU
Vuln Filtering	GF Patterns
XSS	Dalfox
SQLi	SQLMap
RCE	Commix
Redirect	OpenRedireX
CVEs	Nuclei
Network	Nmap
Directories	Dirsearch
OSINT	theHarvester
Alerts	Notify
⚙️ Installation
1️⃣ System Requirements

Linux (Kali / Parrot / Ubuntu)

Go installed

Authorized scope only ⚠️

2️⃣ Install Dependencies (Ubuntu / Debian)
sudo apt update
sudo apt install subfinder assetfinder httpx-toolkit dnsrecon dirsearch theharvester nmap sqlmap -y

3️⃣ Install Go-based Tools
go install github.com/tomnomnom/waybackurls@latest
go install github.com/lc/gau/v2/cmd/gau@latest
go install github.com/tomnomnom/gf@latest
go install github.com/hahwul/dalfox/v2@latest
go install github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest
go install github.com/projectdiscovery/notify/cmd/notify@latest


Update Nuclei templates:

nuclei -ut

4️⃣ Add Go bin to PATH
export PATH=$PATH:~/go/bin

📁 Wordlists Setup

Open Redirect payloads
Create:

~/wordlists/openredirect_payloads.txt


Use payloads from:

https://github.com/payloadbox/open-redirect-payload-list

Dirsearch uses default wordlist (customizable).

🚀 Usage
Make script executable
chmod +x ultimate_recon.sh

Run the script
./ultimate_recon.sh example.com

📂 Output Structure
example.com-recon/
│
├── whois/
├── dns/
├── subdomains/
├── live_hosts/
├── urls/
├── gf_patterns/
├── vuln_scans/
│   ├── xss/
│   ├── sqli/
│   ├── rce/
│   ├── redirects/
│   └── nuclei/
├── nmap/
├── dirsearch/
└── osint/


All outputs are cleanly separated for easy analysis and reporting.

🧠 Workflow Explanation (High-Level)

Information Gathering – WHOIS, DNS, OSINT

Attack Surface Discovery – Subdomains & live hosts

Endpoint Mining – Historical URLs & parameters

Vulnerability Filtering – GF patterns

Automated Exploitation – Dalfox, SQLMap, Commix

CVE & Misconfig Scan – Nuclei

Network & Directory Enumeration

Result Notification (Optional)

⚠️ Legal Disclaimer

This tool is intended only for authorized security testing and bug bounty programs.
Unauthorized usage is illegal.
The author is not responsible for misuse.

🤝 Contribution

Contributions are welcome!

Fork the repo

Add improvements / tools

Submit a Pull Request 🚀

📌 Author

Santosh Kumar
🛡️ Ethical Hacker | Bug Bounty Hunter | Cyber Security Researcher
🏆 Multiple CVEs Published
🌐 Passionate about Web & Network Security

⭐ Support

If you like this project:

⭐ Star the repository

🍴 Fork it

🧠 Share with fellow hackers

🏴‍☠️ Happy Hunting & Hack Responsibly!
