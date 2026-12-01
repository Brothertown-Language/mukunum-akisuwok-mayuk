---
name: network-code
description: Rules for network code — server-authoritative, versioned messages
---

# Network Code Rules

## Server-Authoritative
- All gameplay-critical state (position, health, inventory) MUST be validated server-side
- Client predictions MUST be reconciled with server state on each update
- Clients MUST NOT have authority over gameplay-affecting state without server validation
- Anti-cheat: server MUST enforce rate limits on all client RPCs

## Versioned Messages
- All network messages MUST include a protocol version field
- Message schemas MUST be versioned — breaking changes increment the major version
- Backward-compatible field additions MUST use optional fields with defaults
- Unknown message types MUST be silently dropped, not crash the receiver
