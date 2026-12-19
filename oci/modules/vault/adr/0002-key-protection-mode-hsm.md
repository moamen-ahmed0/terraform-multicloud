# 0002 — HSM key protection mode

- **Status:** Accepted
- **Date:** 2026-05-23

## Context

Every key has a `protection_mode` that says where the actual key lives and where encryption/decryption happens. We have three choices:

1. **HSM** — the key lives inside a tamper-proof chip and never leaves it. When something needs to encrypt or decrypt, the work happens on the chip. A bit slower and a bit more expensive per key.
2. **SOFTWARE** — the key gets loaded into normal server memory whenever it's used. Cheaper and faster, but anyone who can read that server's memory can steal the key.
3. **EXTERNAL** — the key sits in a key manager we run ourselves somewhere else. Every encrypt/decrypt call has to reach out to that system, so if it's down, nothing works.

The keys here protect production secrets like database passwords. If one of these keys leaks, we have a real incident. The extra cost and the few milliseconds of latency from HSM mode are nothing compared to that. Keeping the key on the chip blocks a whole family of attacks — memory dumps, process snooping, side-channel reads — because the key is never sitting in normal memory in the first place.

We use a DEFAULT vault (see [[0001-vault-type-default]]), which still lets us mark individual keys as HSM-backed.

## Decision

Use HSM protection mode for all workload keys.

```hcl
protection_mode = "HSM"
```

Wired at [oci/vault/main.tf:38](../main.tf#L38).

## Alternatives

- **SOFTWARE** — cheaper and lower latency. Rejected: raw key material is exposed to the software process during every crypto operation, which defeats the point of using a managed KMS for production secrets.
- **EXTERNAL** — keeps key material in a customer-run key manager. Rejected: we don't run an external key manager, and taking on that operational burden would add a hard availability dependency to every crypto call without a corresponding security gain.
