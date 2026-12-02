# Enterprise n8n AI Lead Triage & CRM Engine ⚡

[![n8n Compatible](https://img.shields.io/badge/n8n-v1.0%2B-EA4B71?style=for-the-badge&logo=n8n&logoColor=white)](https://n8n.io)
[![Claude 3.5 Sonnet](https://img.shields.io/badge/AI%20Model-Claude%203.5%20Sonnet-D97706?style=for-the-badge&logo=anthropic&logoColor=white)](https://anthropic.com)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg?style=for-the-badge)](LICENSE)
[![Uptime SLA](https://img.shields.io/badge/SLA-99.9%25%20Uptime-10B981?style=for-the-badge)](https://contra.com/mohamed_romih_jj5w3q2x)

A production-grade, autonomous n8n workflow that ingests inbound B2B lead submissions, scores intent with **Claude 3.5 Sonnet**, validates deliverability with **DNS MX lookups**, creates deals in **HubSpot / Salesforce**, and dispatches instant **Telegram push notifications** in **< 2.4 seconds**.

---

## ⚡ The Problem: Speed-to-Lead
> **78% of B2B buyers purchase from the vendor that responds first.**  
> Yet the average B2B company takes **42 hours** to manually review, qualify, and route an inbound inquiry. By the time a sales rep reaches out, the lead is cold or closed with a competitor.

This autonomous n8n workflow closes the gap to **zero seconds**.

---

## 🛠️ Architecture & Workflow Topology

![n8n Workflow Topology](assets/architecture.png)

```
Inbound Webhook
       │
       ▼
Payload Sanitizer & Schema Validator (Regex + PII Scrubbing)
       │
       ▼
DNS MX Record Validation (Zero-Bounce Deliverability Check)
       │
       ▼
Claude 3.5 Sonnet AI Agent (0–100 Score, Tier, Urgency, Budget Analysis)
       │
       ▼
Conditional Logic Router
  ├── Score ≥ 75 (High-Ticket / Enterprise):
  │     ├── Automated HubSpot / Salesforce Deal Creation
  │     └── Priority Telegram / Slack Sentinel Push with 1-Click Action (<2.4s)
  └── Score < 75 (Standard Lead):
        └── Nurture Sequence Auto-Enrollment + 200 OK Response
```

---

## 📊 Sample Structured Execution Output

![Sample Execution Output](assets/execution_output.png)

```json
{
  "status": "success",
  "execution_id": "exec_9f82a17b84c042e8",
  "duration_ms": 2008,
  "lead": {
    "company": "Acme Global Logistics",
    "contact_name": "David Sterling (VP Operations)",
    "verified_email": "d.sterling@acmeglobal.com",
    "email_mx_valid": true,
    "qualification": {
      "score": 94,
      "tier": "ENTERPRISE",
      "budget_estimate_usd": 12500,
      "urgency": "IMMEDIATE",
      "ai_summary": "Requires high-throughput n8n workflow syncing 25k records/day between SAP and HubSpot."
    },
    "integrations": {
      "hubspot_deal_id": "49102",
      "telegram_alert_sent": true
    }
  }
}
```

---

## 🚀 Quick Start (Import in 60 Seconds)

### 1. Import Workflow into n8n
1. Open your n8n workspace (Cloud or Self-Hosted Docker).
2. Click **Add Workflow** > **Import from File...**
3. Select [`workflows/n8n_ai_lead_triage.json`](workflows/n8n_ai_lead_triage.json).

### Additional Production Blueprints
- **[Postgres Stateful Booking & Slot-Locking Blueprint](templates/postgres-stateful-booking-slot-locking/README.md)** — `tstzrange` + `btree_gist` exclusion constraints (`WHERE status <> 'cancelled'`), conflict-safe multi-step chat state recovery (`23P01`), idempotent CRM email upserts, and dead-letter alerting ([`workflow.json`](templates/postgres-stateful-booking-slot-locking/workflow.json), [`schema.sql`](templates/postgres-stateful-booking-slot-locking/schema.sql)).

### 2. Configure Credentials
Add your API credentials in n8n's **Credentials** manager:
- **Anthropic API Key**: `Header Auth` (`x-api-key: your_key`)
- **HubSpot Private App Token**: `Bearer Token` (`Authorization: Bearer pat-...`)
- **Telegram Bot Token & Chat ID**: Set environment variables `TELEGRAM_BOT_TOKEN` and `TELEGRAM_CHAT_ID` or edit the Telegram node directly.

### 3. Test With cURL
```bash
curl -X POST https://your-n8n-instance.com/webhook/lead-intake \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Marcus Vance",
    "company": "Apex Cloud Logistics",
    "email": "m.vance@apexlogistics.io",
    "budget": "$10,000",
    "message": "We need custom n8n data sync between Salesforce and PostgreSQL."
  }'
```

---

## 💼 Need Custom Implementation or Enterprise Integration?

Are you looking to adapt this engine for your specific business requirements? I build, harden, and deploy custom enterprise automation pipelines with **guaranteed 24–48 hour delivery**.

### Custom Deployment Capabilities:
- Connect custom CRMs (Pipedrive, Zoho, Close, Airtable, Notion, or internal PostgreSQL)
- Multi-LLM redundancy (automatic failover between Anthropic Claude and OpenAI GPT-4o)
- Bi-directional sync with ERPs (SAP, NetSuite, Oracle)
- Reverse-proxy deployment on Railway, Docker, AWS ECS, or DigitalOcean

### Hire Me Directly:
- 🌐 **Contra (0% Commission Escrow):** [contra.com/mohamed_romih_jj5w3q2x](https://contra.com/mohamed_romih_jj5w3q2x)
- 🚀 **Fiverr Pro Services:** [fiverr.com/mromih7](https://www.fiverr.com/mromih7)
  - *Fix or Debug Broken n8n / Make.com Workflows:* [fiverr.com/s/vbrqw2r](http://www.fiverr.com/s/vbrqw2r)
  - *Custom Model Context Protocol (MCP) Servers:* [fiverr.com/s/lrvwQKA](http://www.fiverr.com/s/lrvwQKA)
  - *Resilient Python Web Scrapers & Clean Pipelines:* [fiverr.com/s/VrDW9Rz](http://www.fiverr.com/s/VrDW9Rz)

---

## 📄 License
Released under the [MIT License](LICENSE). Free for commercial and personal use. Engineered by **Mohamed Romih** ([MRomih Automations](https://github.com/MRomih-Automations)).
