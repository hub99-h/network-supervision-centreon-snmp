#!/usr/bin/env bash
# Attack simulations used to validate Centreon detection (lab only, isolated network)
# Windows Server target: 10.200.1.50

# 1. Network reconnaissance
nmap -A 10.200.1.50

# 2. CPU and memory stress on the Ubuntu host (5 minutes)
stress --cpu 4 --vm 2 --vm-bytes 1G --timeout 300

# 3. ICMP ping flood (DoS)
sudo hping3 -1 --flood 10.200.1.50

# 4. UDP flood on the SNMP port
sudo hping3 --udp -p 161 --flood 10.200.1.50
