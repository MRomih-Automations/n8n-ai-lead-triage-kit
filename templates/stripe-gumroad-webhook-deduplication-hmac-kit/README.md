# Stripe & Gumroad Webhook Deduplication & HMAC Verification Kit

## Overview
Production-grade webhook ingestion architecture designed by MRomih Automations Lead Systems Architect. Implements bulletproof cryptographic validation and ACID-compliant idempotency control.

## Architecture Features
- **Raw Body Cryptographic Verification:** Evaluates HMAC SHA-256 signatures directly against raw incoming body buffers using Node.js `crypto.timingSafeEqual` to completely eliminate timing attack vulnerabilities.
- **Strict Environment Configuration:** Enforces runtime environment variable ingestion (`STRIPE_WEBHOOK_SECRET` and `GUMROAD_WEBHOOK_SECRET`) with zero fallback defaults.
- **Explicit Webhook Responses:** Features dedicated `Respond to Webhook` termination nodes on both new and duplicate event branches to prevent socket timeouts and hanging HTTP connections from Stripe and Gumroad.

## Setup Instructions
1. Import the workflow JSON into your n8n instance.
2. Configure your PostgreSQL credentials pointing to an instance with the `webhook_events` table setup (`event_id` set as PRIMARY KEY).
3. Set your environment variables in your n8n server configuration:
   - `STRIPE_WEBHOOK_SECRET=whsec_...`
   - `GUMROAD_WEBHOOK_SECRET=your_gumroad_secret`
4. Activate the webhook trigger and map your endpoint URL.