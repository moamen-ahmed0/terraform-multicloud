#!/usr/bin/env python3
"""
Generate the OCI module .drawio sources from a declarative spec.

Each module below is described as boxes + edges + notes; this script renders
them into uncompressed draw.io XML under oci/.

Regenerate after editing a spec:

    python3 generate.py

Icons come from Oracle's official draw.io toolkit, extracted into ocilib.py by
extract_icons.py. (draw.io itself ships no OCI stencil library - stencils/ has
aws, gcp, mscae/azure and cisco, but nothing for Oracle Cloud - which is why
the artwork is embedded rather than referenced by shape name.)
"""

import os
import re
from xml.sax.saxutils import escape as _escape

from ocilib import ICONS


def escape(text):
    """Escape for use inside an XML attribute value.

    Two layers of escaping are needed, because draw.io first XML-decodes the
    `value` attribute and then renders the result as HTML (these shapes set
    html=1):

      1. `<env>` must survive the HTML pass, or the browser treats it as an
         unknown tag and drops it - that silently deletes every placeholder.
         So angle brackets become the literal entity text `&lt;`, which the
         XML pass turns into `&lt;` and the HTML pass renders as `<`.
      2. saxutils.escape does not touch quotes, and a literal " would
         terminate the attribute. Newlines must become entities too.
    """
    text = text.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
    return (_escape(text, {'"': "&quot;", "'": "&apos;"})
            .replace("\n", "&#10;"))

OUT_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "oci")

TEAL = "#1BA1AF"
INK = "#1B4E5E"
RED = "#E8443A"
GREY = "#4D5761"
ORANGE = "#C74634"

# ---------------------------------------------------------------- styles
# Soft look: rounded corners, containers lightly tinted with their border
# colour, cards white on top. One sans-serif font throughout.
FONT = "fontFamily=Helvetica;"
TINT = {TEAL: "#F1F9FA", "#7FB800": "#F6FAEC", GREY: "#F7F8F9", "#F38020": "#FEF4EC"}
S_REGION = ("rounded=1;arcSize=2;absoluteArcSize=0;whiteSpace=wrap;html=1;dashed=1;"
            f"dashPattern=8 6;strokeWidth=1.5;fillColor=none;strokeColor={TEAL};"
            "verticalAlign=top;align=left;spacingLeft=16;spacingTop=10;fontSize=20;"
            f"fontColor=#1A1A1A;{FONT}")


def plain_style(colour):
    """A container: tinted fill, coloured border, title top-left."""
    return ("rounded=1;absoluteArcSize=1;arcSize=16;whiteSpace=wrap;html=1;"
            f"fillColor={TINT.get(colour, '#FFFFFF')};strokeColor={colour};"
            f"verticalAlign=top;align=left;spacingLeft=12;spacingTop=8;fontSize=14;{FONT}")


def node_style(colour):
    """A card: white fill, coloured border, centred text."""
    return ("rounded=1;absoluteArcSize=1;arcSize=12;whiteSpace=wrap;html=1;"
            f"fillColor=#FFFFFF;strokeColor={colour};"
            f"verticalAlign=middle;align=center;fontSize=14;fontColor=#1A1A1A;{FONT}")


S_EDGE = ("edgeStyle=orthogonalEdgeStyle;rounded=0;html=1;endArrow=classic;" + FONT +
          f"strokeColor={GREY};fontSize=12;verticalAlign=bottom;labelBackgroundColor=#FFFFFF;")
S_EDGE_NONE = S_EDGE.replace("endArrow=classic", "endArrow=none")


def cell(cid, value, style, x, y, w, h):
    return (f'        <mxCell id="{cid}" value="{escape(value)}" style="{style}" '
            f'vertex="1" parent="1">\n'
            f'          <mxGeometry x="{x}" y="{y}" width="{w}" height="{h}" as="geometry" />\n'
            f'        </mxCell>\n')


def edge(cid, value, src, dst, style=S_EDGE, exit_xy=None, entry_xy=None):
    """Connect two shapes.

    exit_xy/entry_xy pin the connection points (as 0..1 fractions of the
    shape) so parallel edges leave and arrive at predictable spots instead of
    routing through neighbouring boxes.
    """
    if exit_xy:
        # exitPerimeter=0: use the exact point; otherwise draw.io slides it
        # onto the shape's outline and the run picks up a jog.
        style += f"exitX={exit_xy[0]};exitY={exit_xy[1]};exitDx=0;exitDy=0;exitPerimeter=0;"
    if entry_xy:
        style += f"entryX={entry_xy[0]};entryY={entry_xy[1]};entryDx=0;entryDy=0;entryPerimeter=0;"
    return (f'        <mxCell id="{cid}" value="{escape(value)}" style="{style}" '
            f'edge="1" parent="1" source="{src}" target="{dst}">\n'
            f'          <mxGeometry relative="1" as="geometry" />\n'
            f'        </mxCell>\n')


def icon(cid, name, x, y, size=64, label=None, label_h=44, label_w=280,
         label_dy=0, label_pos="right", drop_caption=False):
    """Place an official OCI icon, optionally with a label underneath.

    The toolkit stores each icon as several `shape=stencil(...)` cells at a
    fixed size. We wrap them in a group scaled to `size` (preserving aspect)
    and rewrite every id/parent so the same icon can appear many times on one
    page without colliding.
    """
    if name not in ICONS:
        raise KeyError(f"unknown OCI icon {name!r}; "
                       f"known: {', '.join(sorted(ICONS))}")
    ic = ICONS[name]
    scale = size / max(ic["w"], ic["h"])
    gw, gh = ic["w"] * scale, ic["h"] * scale

    out = (f'        <mxCell id="{cid}" value="" style="group" vertex="1" '
           f'connectable="0" parent="1">\n'
           f'          <mxGeometry x="{x:.0f}" y="{y:.0f}" '
           f'width="{gw:.0f}" height="{gh:.0f}" as="geometry" />\n'
           f'        </mxCell>\n')

    for i, raw in enumerate(ic["cells"]):
        is_caption = "value=" in raw
        if drop_caption and is_caption:
            continue
        c = re.sub(r'\bid="[^"]+"', f'id="{cid}_{i}"', raw, count=1)
        c = re.sub(r'\bparent="[^"]+"', f'parent="{cid}"', c, count=1)
        if "parent=" not in c:
            c = c.replace("<mxCell ", f'<mxCell parent="{cid}" ', 1)
        # scale the child geometry into the group's coordinate space
        def _scale(m):
            return f'{m.group(1)}="{float(m.group(2)) * scale:.2f}"'
        c = re.sub(r'\b(x|y|width|height)="(-?[\d.eE+-]+)"', _scale, c)
        # The caption's font-size is hardcoded (~17px) while its box scales with
        # the icon, so at small sizes the text wraps into a narrow column over
        # the glyph. Scale the font too, and floor it so it stays legible.
        if is_caption:
            def _font(m):
                return f"font-size:{max(float(m.group(1)) * scale, 9.0):.2f}px"
            c = re.sub(r'font-size:([\d.]+)px', _font, c)
            # The toolkit asks for "Oracle Sans", which is rarely installed, so
            # captions fell back to a serif font. Name sans-serif fallbacks.
            c = c.replace("font-family:Oracle Sans", "font-family:Oracle Sans,Helvetica,Arial,sans-serif")
        out += "        " + c.strip() + "\n"

    # The toolkit artwork already carries the service name (e.g. "NAT
    # Gateway"), so `label` is the extra detail we add - the instance name or
    # a short qualifier. It sits beside the icon (label_pos="right") so the
    # icon's own caption stays directly under the artwork, or underneath
    # (label_pos="below") where there is no horizontal room.
    if label:
        if label_pos == "right":
            # The toolkit caption is centred under the artwork and wraps to a
            # fixed ~110px column, so clear that column rather than the icon's
            # own edge. Sits level with the artwork's vertical centre.
            lx = x + gw / 2 + 55 + 14
            ly = y + gh / 2 - label_h / 2 + label_dy
            align = "align=left;verticalAlign=middle;"
        else:
            lx, ly = x - label_w / 2 + gw / 2, y + gh + 12 + label_dy
            align = "align=center;verticalAlign=top;"
        out += cell(f"{cid}_lbl", label,
                    f"text;html=1;whiteSpace=wrap;{align}"
                    "fontSize=13;fontColor=#5A5A5A;",
                    lx, ly, label_w, label_h)
    return out


def _bbox(name):
    """Bounding box of an icon's artwork (caption excluded), in toolkit units.

    Each stencil's box also holds its caption strip, and the artwork is not
    always centred in it, so edges and captions are placed against this box
    rather than the whole icon.
    """
    ic = ICONS[name]
    boxes = []
    for raw in ic["cells"]:
        if "value=" in raw:
            continue
        g = {k: float(v) for k, v in
             re.findall(r'\b(x|y|width|height)="(-?[\d.eE+-]+)"', raw)}
        x, y = g.get("x", 0.0), g.get("y", 0.0)
        boxes.append((x, y, x + g.get("width", 0.0), y + g.get("height", 0.0)))
    return (min(b[0] for b in boxes), min(b[1] for b in boxes),
            max(b[2] for b in boxes), max(b[3] for b in boxes))


def _scale(name, size):
    ic = ICONS[name]
    return size / max(ic["w"], ic["h"])


def icon_c(cid, name, cx, y, size, **kw):
    """icon() with the artwork (not the whole stencil box) centred on cx."""
    x0, _, x1, _ = _bbox(name)
    return icon(cid, name, cx - (x0 + x1) / 2 * _scale(name, size), y, size=size, **kw)


def glyph_mid(name, y, size):
    """Absolute y of the artwork's vertical centre for an icon placed at y."""
    _, y0, _, y1 = _bbox(name)
    return y + (y0 + y1) / 2 * _scale(name, size)


def glyph_top(name, mid, size):
    """The y to place an icon at so its artwork is centred on `mid`."""
    return mid - (glyph_mid(name, 0, size))


def anchor(name, side):
    """Edge connection point on the artwork, as fractions of the icon box."""
    ic = ICONS[name]
    x0, y0, x1, y1 = _bbox(name)
    cx, cy = (x0 + x1) / 2 / ic["w"], (y0 + y1) / 2 / ic["h"]
    return {"left": (x0 / ic["w"], cy), "right": (x1 / ic["w"], cy),
            "top": (cx, y0 / ic["h"]), "bottom": (cx, 1)}[side]


def glyph(cid, name, cx, y, size, caption, cap_w=240, cap_h=40, font=13):
    """Place an icon centred on cx with our own caption under the artwork.

    For icons whose toolkit caption is wrong or unhelpful here - the peering
    gateway artwork says "Remote Peering Gateway" but we draw an LPG, and there
    is no PostgreSQL artwork so the generic "Database System" stands in.
    """
    out = icon_c(cid, name, cx, y, size, drop_caption=True)
    y1 = _bbox(name)[3] * _scale(name, size)
    out += cell(f"{cid}_cap", caption,
                "text;html=1;whiteSpace=wrap;align=center;verticalAlign=top;"
                f"fontSize={font};fontColor=#1A1A1A;",
                cx - cap_w / 2, y + y1 + 8, cap_w, cap_h)
    return out


def page(name, width, height, body):
    return (f'  <diagram name="{escape(name)}" id="{escape(name)}">\n'
            f'    <mxGraphModel dx="1422" dy="798" grid="1" gridSize="10" guides="1" '
            f'tooltips="1" connect="1" arrows="1" fold="1" page="1" pageScale="1" '
            f'pageWidth="{width}" pageHeight="{height}" math="0" shadow="0">\n'
            f'      <root>\n'
            f'        <mxCell id="0" />\n'
            f'        <mxCell id="1" parent="0" />\n'
            f'{body}'
            f'      </root>\n'
            f'    </mxGraphModel>\n'
            f'  </diagram>\n')


def write(fname, pages):
    path = os.path.join(OUT_DIR, fname)
    with open(path, "w", encoding="utf-8") as fh:
        fh.write('<mxfile host="app.diagrams.net" type="device">\n')
        fh.writelines(pages)
        fh.write('</mxfile>\n')
    print(f"  wrote oci/{fname}")


def region(w, h, x=40, y=40, label="Region (af-casablanca-1)  ·  single availability domain"):
    return cell("region", label, S_REGION, x, y, w, h)


# =============================================================== VAULT
def vault():
    b = region(1320, 560)
    vault_mid = 330
    # label below the glyph: beside it, the key edges run through the text
    b += icon_c("vaultbox", "vault", 245, glyph_top("vault", vault_mid, 130), 130,
                label="<env>-kms-vault · DEFAULT", label_pos="below",
                label_h=24, label_dy=-2)
    b += cell("keygroup", "Workload Keys", plain_style(GREY), 700, 130, 620, 460)
    # 140px pitch: 80px icon + built-in caption. Every key joins one trunk into
    # the vault's right edge - they share the relationship, so one label.
    for i, mid in enumerate((220, 360, 500)):
        b += icon_c(f"key{i}", "key", 960, glyph_top("key", mid, 80), 80,
                    label="<env>-<name> · HSM · AES-256", label_h=34)
        b += edge(f"e{i}", "management_endpoint" if i == 1 else "",
                  f"key{i}", "vaultbox", S_EDGE_NONE,
                  exit_xy=anchor("key", "left"), entry_xy=anchor("vault", "right"))
    write("vault-module.drawio", [page("logical", 1400, 650, b)])


# ================================================================= IAM
def iam():
    # Every entry comes from iam.yaml (var.iam_file).
    b = region(1320, 620)
    b += icon("iambox", "iam", 170, 300, size=120)
    # Two columns on shared centres and three rows on shared glyph mid-lines,
    # so every edge is a straight run. The middle row lines up with the IAM
    # artwork for the same reason.
    col_a, col_b = 600, 940
    row1, row2, row3 = 170, glyph_mid("iam", 300, 120), 560

    # Human identities. The groups label goes underneath: beside it, the
    # membership edge from users runs straight through the text.
    b += icon_c("grp", "user_group", col_a, glyph_top("user_group", row1, 80), 80,
                label="one per entry in groups", label_pos="below",
                label_h=24, label_dy=-2)
    b += icon_c("usr", "user_group", col_b, glyph_top("user_group", row1, 80), 80,
                label="one per entry in users\nconsole login off by default")

    # Machine identities + permissions
    b += icon_c("dg", "user_group", col_a, glyph_top("user_group", row2, 80), 80,
                label="one per entry in dynamic_groups")
    b += icon_c("pol", "policies", col_a, glyph_top("policies", row3, 80), 80,
                label="one per entry in policies\nnamed <env>-<key>")

    # Per-user credentials, sealed into Vault
    b += icon_c("cred", "key", col_b, glyph_top("key", row2, 80), 80,
                label="api_key · auth_token\ncustomer_secret_key")
    b += icon_c("sec", "vault", col_b, glyph_top("vault", row3, 80), 80,
                label="encrypted by the credentials key")

    b += edge("e1", "groups", "grp", "iambox",
              exit_xy=anchor("user_group", "left"), entry_xy=anchor("iam", "top"))
    b += edge("e2", "membership", "usr", "grp",
              exit_xy=anchor("user_group", "left"), entry_xy=anchor("user_group", "right"))
    b += edge("e3", "matching_rule", "dg", "iambox",
              exit_xy=anchor("user_group", "left"), entry_xy=anchor("iam", "right"))
    b += edge("e4", "statements", "pol", "iambox",
              exit_xy=anchor("policies", "left"), entry_xy=anchor("iam", "bottom"))
    b += edge("e5", "per user", "cred", "usr",
              exit_xy=anchor("key", "top"), entry_xy=anchor("user_group", "bottom"))
    b += edge("e6", "stored in", "sec", "cred",
              exit_xy=anchor("vault", "top"), entry_xy=anchor("key", "bottom"))
    write("iam-module.drawio", [page("logical", 1400, 700, b)])


# ============================================================= NETWORK
def network():
    b = region(1300, 620, y=120)
    # VCN title sits in its own band so the gateway row never overlaps the label
    b += cell("vcn", "VCN  ·  <env>-vcn  ·  dns_label = vcn",
              plain_style(GREY), 120, 210, 1100, 450)
    # Subnet row: private / public / vpn. The gateways above sit directly over
    # the subnet edge that uses them, so every run is a straight line.
    b += cell("priv", "Private subnets\nroute table: private", node_style(TEAL), 160, 500, 290, 130)
    b += cell("pub", "Public subnets\nroute table: public", node_style("#7FB800"), 480, 500, 290, 130)
    b += cell("vpnsn", "VPN subnets  ·  proxy VMs\nroute table per vpn file entry",
              node_style(TEAL), 800, 500, 290, 130)
    # The stencils caption themselves ("NAT Gateway"), so no extra label.
    b += icon_c("sgw", "sgw", 160 + 290 * 0.25, 290, 80)
    b += icon_c("nat", "nat", 160 + 290 * 0.75, 290, 80)
    b += icon_c("igw", "igw", 480 + 290 * 0.5, 290, 80)
    b += icon_c("flow", "flow_logs", 945, 290, 80)
    b += edge("e1", "", "pub", "igw", S_EDGE_NONE, exit_xy=(0.5, 0), entry_xy=anchor("igw", "bottom"))
    b += edge("e2", "", "priv", "nat", S_EDGE_NONE, exit_xy=(0.75, 0), entry_xy=anchor("nat", "bottom"))
    b += edge("e3", "", "priv", "sgw", S_EDGE_NONE, exit_xy=(0.25, 0), entry_xy=anchor("sgw", "bottom"))

    # Peering and VPN gateways attach to the VCN, so they sit just inside its
    # right edge; what they connect to lives outside the region.
    lpg_mid, drg_mid = 330, 565          # drg level with the VPN subnets
    b += glyph("lpg", "peering_gw", 1160, glyph_top("peering_gw", lpg_mid, 80), 80,
               "LPG\none per peering", cap_w=120)
    b += glyph("drg", "drg", 1160, glyph_top("drg", drg_mid, 80), 80, "DRG", cap_w=120, cap_h=22)
    b += edge("e4", "", "vpnsn", "drg", S_EDGE_NONE, exit_xy=(1, 0.5), entry_xy=anchor("drg", "left"))

    b += cell("peer", "Peer VCN\nanother tenancy, same region",
              node_style(GREY) + "dashed=1;", 1420, lpg_mid - 35, 230, 70)
    b += glyph("cpe", "cpe", 1535, glyph_top("cpe", drg_mid, 80), 80,
               "CPE  ·  partner / on-prem firewall", cap_w=240, cap_h=22)
    b += edge("e5", "LPG peering", "lpg", "peer", S_EDGE_NONE,
              exit_xy=anchor("peering_gw", "right"), entry_xy=(0, 0.5))
    b += edge("e6", "IPSec  ·  2 tunnels", "drg", "cpe", S_EDGE_NONE,
              exit_xy=anchor("drg", "right"), entry_xy=anchor("cpe", "left"))
    # Route tables, security lists and the peering/VPN detail are written up in
    # docs/network.md rather than drawn as a side legend.
    write("network-module.drawio", [page("logical", 1720, 780, b)])


# ====================================================== OBJECT STORAGE
def objectstorage():
    b = region(1320, 560)
    # Vault and key share a row so the "key lives in the vault" run is straight;
    # the bucket sits under its key, the policy apart from both runs.
    row1, row2 = 200, 450
    b += icon_c("vaultbox", "vault", 260, glyph_top("vault", row1, 110), 110,
                label="shared vault", label_pos="below", label_h=24, label_dy=-2)
    b += icon_c("key", "key", 940, glyph_top("key", row1, 80), 80,
                label="<bucket>-key")
    b += icon_c("policy", "policies", 560, glyph_top("policies", row2, 80), 80,
                label="<bucket>-policies\nlets Object Storage use the key")
    b += icon_c("bucket", "bucket", 940, glyph_top("bucket", row2, 80), 80,
                label="<bucket>")
    b += edge("e1", "", "key", "vaultbox", S_EDGE_NONE,
              exit_xy=anchor("key", "left"), entry_xy=anchor("vault", "right"))
    b += edge("e2", "kms_key_id", "bucket", "key", S_EDGE,
              exit_xy=anchor("bucket", "top"), entry_xy=anchor("key", "bottom"))
    write("objectStorage-module.drawio", [page("logical", 1400, 640, b)])


# ============================================================ DATABASE
def database():
    # One entry per DB system in the databases file, under mysql: or postgresql:.
    b = region(1180, 610, y=110)
    b += cell("vcn", "Virtual Cloud Network (VCN)", plain_style(GREY), 130, 200, 1000, 450)
    sub_x, sub_y, sub_w, sub_h = 340, 380, 760, 240
    b += cell("subnet", "database subnet  (private)  ·  one NSG per DB system",
              plain_style(TEAL), sub_x, sub_y, sub_w, sub_h)
    # Gateways sit over / beside the subnet edge that uses them (straight runs).
    b += icon_c("nat", "nat", sub_x + sub_w * 0.25, 230, 75)
    sgw_mid = sub_y + sub_h / 2
    b += icon_c("sgw", "sgw", 205, glyph_top("sgw", sgw_mid, 75), 75)
    b += glyph("vault", "vault", 205, 250, 70, "KMS key + credentials\nsecret per DB", cap_w=200)
    b += edge("d1", "", "subnet", "nat", S_EDGE_NONE,
              exit_xy=(0.25, 0), entry_xy=anchor("nat", "bottom"))
    b += edge("d2", "", "subnet", "sgw", S_EDGE_NONE,
              exit_xy=(0, 0.5), entry_xy=anchor("sgw", "right"))

    # Side by side, captions underneath. There is no PostgreSQL artwork in the
    # toolkit, so the generic Database System icon stands in for it.
    row_mid = sub_y + 110
    # The MySQL dolphin reads small next to the plain DB-system drum at the same
    # nominal size, so each gets its own size to look alike on the row.
    for i, (cid, ico, size, cap) in enumerate((
            ("my", "mysql", 100, "MySQL\n<env>-<scope>-mysql"),
            ("rep", "mysql", 100, "read replica\noptional"),
            ("pg", "db_system", 70, "PostgreSQL\n<env>-<scope>-postgresql"))):
        b += glyph(cid, ico, sub_x + 130 + i * 250, glyph_top(ico, row_mid, size), size,
                   cap, cap_w=220)
    b += edge("d3", "replicates", "my", "rep", S_EDGE + "dashed=1;",
              exit_xy=anchor("mysql", "right"), entry_xy=anchor("mysql", "left"))

    # allowed_cidrs: extra sources outside the VCN (e.g. a peered network)
    # that the NSG lets in on the DB port, on top of the VCN CIDR.
    b += cell("cidrs", "allowed_cidrs\ne.g. a peered network",
              node_style(GREY) + "dashed=1;", 1240, sub_y + sub_h / 2 - 35, 200, 70)
    b += edge("d4", "3306 / 5432", "cidrs", "subnet", S_EDGE,
              exit_xy=(0, 0.5), entry_xy=(1, 0.5))
    # Route table, security list, NSG and key/secret detail live in
    # docs/database.md rather than in a side legend.
    write("database-module.drawio", [page("logical", 1480, 760, b)])


# ========================================================== CLOUDFLARE
def cloudflare():
    # Cloudflare edge, NAT Gateway and the VM share one centre line, so the
    # outbound run is straight all the way up.
    cx = 710
    b = cell("cf", "Cloudflare edge", node_style("#F38020"), cx - 110, 40, 220, 70)
    b += region(1180, 630, y=230)
    b += cell("vcn", "Virtual Cloud Network (VCN)", plain_style(GREY), 130, 320, 1000, 450)
    b += icon_c("nat", "nat", cx, 350, 75)
    b += icon_c("igw", "igw", 950, 350, 75)
    b += icon_c("sgw", "sgw", 205, 600, 75)
    b += icon_c("vault", "vault", 205, 460, 70)
    b += cell("subnet", "cloudflare-subnet  (private subnet)", plain_style(TEAL), 340, 500, 740, 250)
    # own caption: the toolkit's VM artwork is captioned "Virtual Macine"
    b += glyph("vm", "vm", cx, 580, 100, "cloudflared VM", cap_w=200, cap_h=24, font=14)
    # The instance has assign_public_ip = false and sits in a private subnet, so
    # its outbound tunnel (TCP/UDP 7844) leaves through the NAT Gateway - it does
    # not reach the Cloudflare edge directly.
    b += edge("e1", "", "vm", "nat", S_EDGE,
              exit_xy=anchor("vm", "top"), entry_xy=anchor("nat", "bottom"))
    b += edge("e2", "outbound tunnel", "nat", "cf", S_EDGE,
              exit_xy=anchor("nat", "top"), entry_xy=(0.5, 1))
    # Route table, security list, NSG and the Vault SSH secret are written up in
    # docs/cloudflare.md rather than drawn as a side legend.
    write("cloudflare-module.drawio", [page("logical", 1300, 900, b)])


# ============================================ Subnet containers (env topologies)
# Used by generate_envs.py. Subnets are containers: the workloads that run in
# each one are drawn INSIDE the subnet border.

SN_TITLE = ("text;html=1;whiteSpace=wrap;align=center;verticalAlign=top;"
            "fontSize=16;fontColor=#1A1A1A;")
SN_SUB = ("text;html=1;whiteSpace=wrap;align=center;verticalAlign=top;"
          "fontSize=13;fontColor=#7A7A7A;")
SN_BODY = ("text;html=1;whiteSpace=wrap;align=center;verticalAlign=top;"
           "fontSize=14;fontColor=#5A5A5A;")
SN_BODY_MID = ("text;html=1;whiteSpace=wrap;align=center;verticalAlign=middle;"
               "fontSize=14;fontColor=#5A5A5A;")

# Header strip for the subnet name + CIDR line; the icon/caption block is
# centred in whatever remains, so every subnet reads the same regardless of
# whether it holds an icon or plain text.
SN_HEAD = 60
SN_ICON = 80
# Some artwork reads small or large next to the square rack/gateway glyphs at
# the same nominal size, so it gets its own size to look alike on a row.
SN_ICON_SIZE = {"mysql": 92, "db_system": 62, "dns": 64, "container": 72}
# Caption rows reserved in every subnet body, so one box's caption length never
# shifts its glyph relative to the captions beside it.
SN_CAP_LINES = 2
# A stencil's box includes the caption strip we drop, so the glyph itself ends
# at roughly 68% of the scaled height. Only used for the shared baseline.
SN_GLYPH = 0.68


def subnet(cid, name, sub, x, y, w, h, colour, items):
    """A subnet container with its contents drawn inside the border.

    items is a list of (icon_name, caption) - icon_name None renders text only.
    The icon+caption block is vertically centred in the body area.
    """
    out = cell(cid, "", node_style(colour), x, y, w, h)
    out += cell(f"{cid}_t", name, SN_TITLE, x + 6, y + 12, w - 12, 22)
    out += cell(f"{cid}_s", sub, SN_SUB, x + 6, y + 34, w - 12, 20)
    n = len(items)
    if not n:
        return out

    body_top, body_h = y + SN_HEAD, h - SN_HEAD
    slot = (w - 20) / n
    # Centre the (icon + caption) pair as a unit, using a caption height that is
    # the same for every subnet, so glyphs and captions line up across the grid.
    ref_glyph = SN_ICON * SN_GLYPH
    block = ref_glyph + 6 + 20 * SN_CAP_LINES
    cap_top = body_top + (body_h - block) / 2 + ref_glyph + 6

    for i, (ico, cap) in enumerate(items):
        cx = x + 10 + i * slot
        if not ico:
            out += cell(f"{cid}_c{i}", cap, SN_BODY_MID,
                        cx, body_top + (body_h - 20 * SN_CAP_LINES) / 2,
                        slot, 20 * SN_CAP_LINES)
            continue
        size = SN_ICON_SIZE.get(ico, SN_ICON)
        # every artwork's bottom sits on the shared caption line
        art_bottom = _bbox(ico)[3] * _scale(ico, size)
        out += icon_c(f"{cid}_i{i}", ico, cx + slot / 2, cap_top - 6 - art_bottom,
                      size, drop_caption=True)
        out += cell(f"{cid}_c{i}", cap, SN_BODY, cx, cap_top, slot, 20 * SN_CAP_LINES + 6)
    return out


if __name__ == "__main__":
    os.makedirs(OUT_DIR, exist_ok=True)
    print("Generating OCI module diagrams...")
    vault()
    iam()
    network()
    objectstorage()
    database()
    cloudflare()
    print("Done.")
