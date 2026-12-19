# OCI Infrastructure Diagrams

draw.io sources for the OCI Terraform modules. `.drawio` files are plain XML, so they diff in review like any
other source file.

```
diagrams/
├── generate.py        # module diagrams, from a declarative spec
├── export.sh          # renders .drawio -> .svg / .png
├── oci/               # module diagram sources
├── exports/           # module diagram renders (generated)
└── docs/              # one write-up per module diagram
```

## Run it

```bash
python3 generate.py                       # rebuild the module .drawio sources
./export.sh png                           # render all -> png
./export.sh                               # render all -> svg
```

Exporting needs the draw.io desktop app: `brew install --cask drawio`
(set `DRAWIO_BIN` if it lives elsewhere). Commit both the source and the export.

## Edit a module diagram

Change the spec in `generate.py` and re-run it — that keeps styling uniform.
You can also open a `.drawio` directly (VS Code `hediet.vscode-drawio`, the
desktop app, or app.diagrams.net), but the generators **overwrite** these
files, so fold hand-edits back into the spec.

| Source (`oci/`) | Docs | Module |
|---|---|---|
| `network-module.drawio` | [network.md](docs/network.md) | `network/` |
| `vault-module.drawio` | [vault.md](docs/vault.md) | `vault/` |
| `iam-module.drawio` | [iam.md](docs/iam.md) | `iam/` |
| `objectStorage-module.drawio` | [objectStorage.md](docs/objectStorage.md) | `objectStorage/` |
| `database-module.drawio` | [database.md](docs/database.md) | `database/` (MySQL + PostgreSQL) |
| `cloudflare-module.drawio` | [cloudflare.md](docs/cloudflare.md) | `cloudflareTunnel/` |

Not yet drawn as module diagrams: `oke/`, `dns/`, `observability/`, `tagging/`.

## Icons

Official Oracle artwork, extracted by `extract_icons.py` into `ocilib.py` and
embedded as `shape=stencil(...)` so the files stay self-contained. To add one,
put its toolkit title in the `WANTED` map, re-run `extract_icons.py`, then use
the short name via `icon()` / `icon_c()` / `glyph()`.

Available: vault, key, key_vault, iam, policies, user_group, nsg, security_list,
igw, nat, sgw, vcn, drg, cpe, peering_gw, route_table, customer_dc, dns,
object_storage, bucket, mysql, db_system, goldengate, oke, functions, vm,
container, load_balancer, flex_load_balancer, flow_logs, logging.

The toolkit has no LPG or PostgreSQL artwork: the LPG uses `peering_gw` (Remote
Peering Gateway) and PostgreSQL uses the generic `db_system`, each with its own
caption.

## Gotcha: `<env>` placeholders

draw.io XML-decodes the `value` attribute and *then* renders it as HTML, so a
single-escaped `&lt;env&gt;` becomes a literal `<env>` — dropped as an unknown
tag, with no error. `generate.py` double-escapes to survive both passes; if you
hand-edit the raw XML, write `&amp;lt;env&amp;gt;`.
