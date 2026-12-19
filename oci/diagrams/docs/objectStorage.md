# Object Storage

![objectStorage](../exports/objectStorage-module.svg)

One set per entry in the buckets file (`buckets_file`):

| Resource | Detail |
|---|---|
| Bucket | `<bucket>` — private (`NoPublicAccess`), Standard tier, versioning on, encrypted with its own key |
| KMS key | `<bucket>-key`, HSM-backed AES-256, created in the shared Vault |
| IAM policy | `<bucket>-policies` — lets the Object Storage service use that one key |

The policy is scoped to the one key:

```
Allow service objectstorage-<region> to use keys in compartment id <id>
where target.key.id = '<key ocid>'
```

**`time_sleep.iam_propagation`** — 30s wait between the policy and the bucket.
IAM changes are eventually consistent, and bucket creation fails if the policy
hasn't propagated yet.
