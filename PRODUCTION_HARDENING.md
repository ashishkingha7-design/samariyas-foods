# Samariya's Foods — Production hardening notes

## Implemented in the website source
- Menu price sorting (low-to-high / high-to-low).
- Maximum-price filtering.
- Admin bulk status changes using the existing admin_set_order_status RPC.

## Infrastructure work still required
- DDoS protection: configure Vercel Firewall or an upstream WAF, bot protection and edge rate limits.
- Field encryption: implement in a trusted server/Edge Function with managed keys; never expose encryption keys in browser JavaScript.
- mTLS, egress controls, service discovery and separate service pools are server-to-server infrastructure settings, not front-end features.
- Account enumeration protection and device/session controls must be configured in Supabase Auth and trusted server-side admin tooling.
- Cache stampede protection requires coordinated server-side caching.
- Event streaming is already represented by the Supabase Realtime order subscription in the existing page; verify publication and RLS settings in Supabase.

Do not treat the infrastructure items above as active until configured and tested in the hosting and database providers.