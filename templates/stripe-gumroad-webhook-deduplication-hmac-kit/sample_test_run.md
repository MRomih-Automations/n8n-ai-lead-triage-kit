# Sample Test Runs

## Test Run 1: Valid Stripe Webhook
- **Payload:** `{"id": "evt_12345", "type": "payment_intent.succeeded"}`
- **Headers:** `stripe-signature: t=1672531199,v1=a1b2c3d4e5f6...`
- **Result:** HMAC verified successfully against raw request body using `crypto.timingSafeEqual`. Inserted into PostgreSQL idempotency table. Responded with HTTP 200 JSON confirmation within 50ms, preventing Stripe gateway timeout.

## Test Run 2: Duplicate Gumroad Webhook Event
- **Payload:** `{"sale_id": "sale_98765", "resource_name": "sale"}`
- **Headers:** `x-gumroad-signature: f6e5d4c3b2a1...`
- **Result:** HMAC verified. PostgreSQL `ON CONFLICT DO NOTHING` returned an empty row set. Workflow routed execution down the duplicate branch and cleanly executed the `Respond to Webhook` node returning confirmation status to Gumroad without running downstream side effects.