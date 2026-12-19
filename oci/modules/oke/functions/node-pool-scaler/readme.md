# OKE node-pool scaler

Function behind `scheduled_scaling` in the [oke module](../../). See [ADR 0006](../../adr/0006-scheduled-worker-scaling.md).

Per scheduled pool: sets the `ClusterAutoscaler` add-on's `nodes` bounds, then the pool size — `0` going down, `<min>` coming back. Both writes, in that order, are what let every pool (including the one the autoscaler runs on) reach zero. Pools not in its config are untouched.

## Config (env vars, set by Terraform)

| Key                | Value                                              |
| ------------------ | ---------------------------------------------------|
| `SCALE_ACTION`     | `down` or `up`                                     |
| `OKE_CLUSTER_ID`   | cluster OCID                                       |
| `NODE_POOL_BOUNDS` | `{"<pool ocid>": {"min": 2, "max": 3}}`            |
| `ADDON_NAME`       | `ClusterAutoscaler`                                |

Auth: the function's own resource principal, granted `manage cluster-family` in `oci_identity_policy.oke_node_pool_scaler`.

## Build and deploy

```bash
docker login af-casablanca-1.ocir.io -u '<namespace>/<username>' -p '<auth token>'
../../scripts/build-node-pool-scaler.sh          # builds and pushes the next tag
../../scripts/build-node-pool-scaler.sh --check <image>   # is it in OCIR?
../../scripts/build-node-pool-scaler.sh --latest           # newest tag in OCIR
```

Paste the printed image into the module, then apply — a push alone doesn't deploy, since OCI pins the function to the digest it resolved at apply time. Always pin an exact tag, never `:latest`.

```hcl
scheduled_scaling = {
  enabled = true
  image   = "af-casablanca-1.ocir.io/<namespace>/oke/node-pool-scaler:0.1.0"
}
```

Crons are UTC (no `local_time_zone` on this provider version); defaults are 20:00/08:00 Cairo summer time, an hour off in winter.

## Operating it

```bash
oci fn function invoke --function-id <function ocid> --file - --body ''

oci ce cluster get-addon --cluster-id <cluster ocid> --addon-name ClusterAutoscaler \
  --query 'data.configurations[?key==`nodes`].value'

oci ce node-pool list --cluster-id <cluster ocid> --compartment-id <compartment ocid> \
  --query 'data[].{pool:name,size:"node-config-details".size}'

oci resource-scheduler schedule get --schedule-id <schedule ocid> \
  --query 'data.{last:"time-last-run",status:"last-run-status",next:"time-next-run"}'
```

Function logs: the Functions application's OCI Logging log group, if enabled.

**Expect:** plan drift on the add-on while scaled down (apply restores it; pool size is untouched — `ignore_initial_pool_size = true`); a cold-start morning (every pod reschedules from zero, so wake the cluster before people need it); one failed pool doesn't block the rest.
