# Cloudflare Tunnel

![cloudflare](../exports/cloudflare-module.svg)

| Resource | Detail |
|---|---|
| Compute instance | `VM.Standard.E6.Flex` (2 OCPU / 4 GB), Oracle Linux 9, AD-1 |
| Placement | private only (`assign_public_ip = false`), attached to the NSG |
| Vault secret | shared SSH private key (`<env>-tunnel-ssh-key`) |
| Vault secret | tunnel token (`<env>-tunnel-token`), set by hand |
| KMS key | `<env>-cloudflare-tunnel-key`, encrypts both secrets |
| IAM policy | only this instance may read only the token secret |

## Networking

| | |
|---|---|
| Route table | private — `0.0.0.0/0` via NAT, OCI services via SGW |
| Security list | private — ingress: TCP from VCN only + ICMP 3/4 · egress: allow all |
| NSG | ingress TCP 22 from `ssh_cidrs` · egress allow all |

**Bootstrap** — `user_data` installs `cloudflared`, the OCI CLI, and a
`cloudflared-token-sync` timer. Every minute it reads the token from the Vault
(instance principal) and installs or restarts `cloudflared` if it changed. The
token never touches Terraform state; rotate it by setting a new version in the
Vault console. The running VM picks it up within a minute, and the next
`terraform apply` sees the new version and replaces the instance.

**Why no ingress** — the tunnel dials *out* to the Cloudflare edge, so nothing
from the internet needs to reach in. The instance has no public IP and the
subnet stays private.

Any authorized teammate can fetch the SSH key from the Vault to reach the
instance:

```bash
oci secrets secret-bundle get-secret-bundle-by-name \
  --secret-name <env>-tunnel-ssh-key --vault-id <vault-ocid> \
  --query 'data."secret-bundle-content".content' --raw-output \
  | base64 --decode > ~/.ssh/<env>-tunnel-ssh-key
chmod 600 ~/.ssh/<env>-tunnel-ssh-key
```
