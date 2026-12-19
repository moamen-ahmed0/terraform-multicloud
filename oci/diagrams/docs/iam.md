# IAM

![iam](../exports/iam-module.svg)

Users, groups, dynamic groups and policies, all read from one YAML file
(`iam_file`).

| Resource | Detail |
|---|---|
| Groups | one per entry in `groups` |
| Users | one per entry in `users`; `groups:` on a user creates the memberships |
| Console login | off for every user unless the user sets `disable_console: false` |
| Dynamic groups | one per entry in `dynamic_groups`; members matched by `matching_rule` |
| Policies | one per entry in `policies`, named `<env>-<key>`, in the entry's `compartment_id` (default: the module's) |

`${compartment_id}` in a matching rule or a policy statement is replaced with
the module's compartment OCID.

**Dynamic groups** grant permissions to OCI *resources* (compute instances, OKE
clusters, functions) rather than humans, so those resources can call OCI
services without stored credentials:

```
Dynamic group: prod-instances -> ALL {instance.compartment.id = '<compartment X>'}
Policy:        Allow dynamic-group prod-instances to use keys in compartment X
```

**Credentials** — a user with `api_key`, `auth_token` or `customer_secret_key`
set gets that credential generated and written to a Vault secret
(`<user>-api-key`, `<user>-auth-token`, `<user>-customer-secret-key`),
encrypted with the module's own key `<env>-iam-credentials-key`. The key is
only created when at least one user asks for a credential.

Groups and policies use `lifecycle.create_before_destroy`, so a replacement
never leaves a permissions gap.
