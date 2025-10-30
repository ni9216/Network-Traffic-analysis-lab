Mini SOC Log Monitoring and Incident Response Project

This repo spins up a minimal SOC lab using Elastic Stack (Elasticsearch, Kibana, Logstash) plus sample Linux/Windows logs and simulated malware alerts. It includes dashboards, generators, and an incident report template.

Stack
- Elasticsearch 8.12 (single node, security disabled for lab)
- Kibana 8.12
- Logstash 8.12
- Filebeat 8.12 (ships local sample logs to Logstash)

Directory Structure
- docker-compose.yml
- logstash/pipeline/logstash.conf
- filebeat/filebeat.yml
- data/logs/linux/{auth.log,sudo.log}
- data/logs/windows/windows-security.csv
- data/logs/malware/malware.log
- scripts/generate_events.sh
- kibana/export.ndjson (index pattern + dashboard + saved searches)
- docs/Incident_Report_Template.md

Prereqs
- Docker and Docker Compose installed
- Ports free: 9200 (Elasticsearch), 5601 (Kibana), 5044 (Logstash Beats input)

Quick Start
1) Start the stack
   docker compose up -d

   First boot can take ~1-3 minutes. Verify:
   - Elasticsearch: http://localhost:9200
   - Kibana: http://localhost:5601

2) Generate sample events (optional burst)
   chmod +x scripts/generate_events.sh
   ./scripts/generate_events.sh burst

   Or continuously:
   ./scripts/generate_events.sh loop

3) Import Kibana saved objects
   - Open Kibana > Stack Management > Saved Objects > Import
   - Import kibana/export.ndjson
   - Open Dashboard: "Mini SOC Monitoring"

Data Model & Tags
- Index pattern: soc-*
- Tags:
  - login_failure: failed SSH logins (Linux) or Windows 4625
  - sudo_escalation: Linux sudo activity
  - malware_alert: simulated malware detections (EICAR/EDR)

Core Dashboards
- Login Failures: failed SSH/Windows logons
- Sudo Escalations: Linux privilege escalations
- Malware Alerts: simulated detections

Basic Correlation Examples
- Same IP shows multiple login_failure events in a short window
- login_failure for a user followed by sudo_escalation from same host
- malware_alert on a host with recent login_failure spikes

Kibana KQL Snippets
- All login failures:
  tags : "login_failure"
- Linux sudo escalations in last 1h:
  tags : "sudo_escalation" and host : "ubuntu-server" and @timestamp >= now-1h
- Malware alerts with EICAR:
  tags : "malware_alert" and message : "EICAR"

Investigations & Incident Reports
- Use docs/Incident_Report_Template.md to document cases
- Suggested workflow:
  1) Identify spike or alert in dashboard
  2) Drill down to related events (host, user, IP)
  3) Form a hypothesis (e.g., brute force -> sudo -> malware)
  4) Validate with time-ordered event views
  5) Record artifacts, IOCs, and timeline in the template

Maintenance
- Stop stack: docker compose down
- Reset data: docker compose down -v

Notes
- This lab uses simulated logs. To ingest real hosts, point Beats/agents at Logstash (5044) or Elasticsearch (9200) and extend pipelines.
- Security is disabled for simplicity; do not expose outside a lab network.
