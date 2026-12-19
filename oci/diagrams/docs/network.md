# Network

![network](../exports/network-module.svg)

Submodules: **vcn** (VCN + IGW + NAT + SGW) · **subnets** (+ the two security
lists) · **route-tables** · **flow-logs** · **peering** (LPG) · **vpn** (DRG,
IPSec, VPN subnets and proxy VMs).

Inputs that shape it:

| Input | Holds |
|---|---|
| `subnets_file` | `subnets` (`newbits` / `netnum` / `is_private`), `associations` (route table → subnets), optional `extra_route_tables` |
| `vpn_file` | optional — VPN `subnets`, `route_tables`, `connections` (CPE + IPSec) and `proxies` |
| `peerings` | same-region cross-tenancy peerings, one LPG each (`requestor` or `acceptor`) |

Every subnet is `cidrsubnet(<vcn cidr>, newbits, netnum)`, so blocks never
overlap and each size class keeps its own range. Each environment's `subnets.yaml`
is in [envs/](../../envs/).

## Route tables

| Table | Routes |
|---|---|
| public | `0.0.0.0/0` via the Internet Gateway |
| private | `0.0.0.0/0` via the NAT Gateway, all OCI services via the Service Gateway |
| `extra_route_tables` entry | NAT and/or Service Gateway rules, per its `nat_gateway` / `service_gateway` flags |
| VPN route table (vpn file) | the connection's `peer_cidrs` via the DRG, plus NAT / SGW per its flags |

A peering adds its `peer_cidrs` via its LPG to every table in its
`route_table_keys` (default `private`).

The private table's `SERVICE_CIDR_BLOCK` route means traffic to Object Storage,
OCIR and Vault never leaves Oracle's network.

## Security lists

Subnet-level. One per subnet type, attached to every subnet of that type (VPN
subnets use the private one).

| List | Ingress | Egress |
|---|---|---|
| public | TCP from the VCN · HTTP 80 / HTTPS 443 from the internet · ICMP 3/4 (PMTUD) | allow all |
| private | TCP from the VCN only · ICMP 3/4 (PMTUD) | allow all |

> ICMP Type 3 Code 4 is Path MTU Discovery — it lets routers say "your packet is
> too big, use a smaller size". Without it connections hang instead of failing.

## NSGs

Resource-level, attached to VNICs, created by the module that owns the
resource. Egress is allow-all on all of them.

| NSG | Ingress | Defined in |
|---|---|---|
| `<env>-<scope>-mysql-nsg` | TCP 3306 + 33060 from the VCN CIDR · 3306 from each `allowed_cidrs` entry | [`database/mysql/`](../../modules/database/mysql/main.tf) |
| `<env>-<scope>-postgresql-nsg` | TCP 5432 from the VCN CIDR and each `allowed_cidrs` entry | [`database/postgresql/`](../../modules/database/postgresql/main.tf) |
| `<env>-cloudflare-tunnel-nsg` | TCP 22 from `ssh_cidrs` | [`cloudflareTunnel/`](../../modules/cloudflareTunnel/main.tf) |
| DNS listener NSG | TCP + UDP 53 from the VCN CIDRs | [`dns/`](../../modules/dns/main.tf) |
| OKE — cp · workers · pods · pub_lb · int_lb | upstream OKE module | [`oke/`](../../modules/oke/main.tf) |

Security lists and NSGs are additive — traffic must pass the subnet's security
list **and** every NSG on the VNIC.

## Pod networking

VCN-native (`cni_type = "npn"`): one VCN IP per pod, drawn from the pods subnet
and attached to worker nodes as secondary VNICs. Pods get real VCN addresses
rather than overlay ones, which is why that subnet is a `/20`. Pods *run* on the
worker nodes in the workload subnet; the pods subnet only supplies their
addresses.

## Flow logs

Collected into the `<env>-vcn-flow-logs` log group. VPN tunnels log to their own
`<env>-vpn-logs` group.
