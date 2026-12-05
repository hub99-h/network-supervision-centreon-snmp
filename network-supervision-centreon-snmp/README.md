# Network Supervision & Security Monitoring with Centreon and SNMP

Academic project (PFA, 2025–2026): a monitoring platform that supervises Windows and Linux hosts over SNMP, detects simulated attacks in real time, and applies security best practices aligned with ISO 27001 and the NIST Cybersecurity Framework.

**Stack:** Centreon on AlmaLinux 8.8 · SNMP v2c · Windows Server 2008 R2 · Ubuntu 24.04 · rsyslog · Nmap · hping3 · stress · VMware Workstation

![Centreon services grid](screenshots/03-centreon-services-grid.png)

## Setup

- Centreon installed from the official ISO, with the Base, Linux SNMP and Windows SNMP plugin packs.
- SNMP v2c on each host, with read-only access limited to the Centreon server's IP.
- Metrics polled every 5 minutes, with WARNING / CRITICAL thresholds:

| Metric | Warning | Critical |
|---|---|---|
| CPU | 80% | 90% |
| Memory | 80% | 90% |
| Swap | 60% | 80% |
| Disk | 80% | 90% |
| Ping latency | > 200 ms | > 500 ms |
| System load | > 2 | > 5 |

## Attack simulation and detection

| Attack | Tool | Target | Centreon result |
|---|---|---|---|
| Network reconnaissance | `nmap -A` | Windows Server | Open ports and services mapped (risk assessment input) |
| CPU and memory stress | `stress` | Ubuntu | CPU and Swap CRITICAL, automatic recovery after the attack |
| Ping flood (DoS) | `hping3 -1 --flood` | Windows Server | Host DOWN |
| UDP flood on SNMP port 161 | `hping3 --udp` | Windows Server | SNMP disrupted, host DOWN |

The exact commands are in [`attack-simulation.sh`](attack-simulation.sh).

| Ping flood | Windows Server DOWN in Centreon |
|---|---|
| ![](screenshots/04-hping3-ping-flood.png) | ![](screenshots/05-windows-host-down.png) |

## Hardening and resilience

- **Log centralization:** rsyslog forwards all host logs to Centreon ([`config/rsyslog-forward.conf`](config/rsyslog-forward.conf)).
- **SSH hardening:** root login disabled ([`config/sshd_config.excerpt`](config/sshd_config.excerpt)).
- **SNMP access control:** only the Centreon server can query hosts ([`config/snmpd.conf.excerpt`](config/snmpd.conf.excerpt)).
- **Patch management and backups:** regular updates and VMware snapshots following the 3-2-1 rule.
- **Least privilege:** unused Centreon accounts disabled.

## NIST CSF alignment

| Function | Implementation |
|---|---|
| Identify | Asset inventory of the VMs; risk assessment from the Nmap reconnaissance |
| Protect | SSH hardening, SNMP whitelist, unnecessary services disabled, patching |
| Detect | Real-time SNMP monitoring, syslog centralization, threshold alerts |
| Respond | Attacks detected as CRITICAL or DOWN alerts, recovery tracked |
| Recover | VMware snapshot strategy and documented restart procedures |

In production, SNMP v3 (authentication and encryption) should replace v2c.
