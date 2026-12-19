"""
OKE worker-node scheduled scaler.

Invoked by an OCI Resource Scheduler schedule (wired in oci/oke/main.tf). For
each scheduled node pool it moves the Cluster Autoscaler's bounds and then the
pool size itself:

    SCALE_ACTION=down -> bounds 0:0:<pool_id>,         then node pool size 0
    SCALE_ACTION=up   -> bounds <min>:<max>:<pool_id>, then node pool size <min>

Bounds first, so the autoscaler never fights the resize. The function drives the
size rather than leaving it to the autoscaler because the autoscaler runs *on*
these nodes: it cannot evict its own pod, and once the last node is gone there
is nothing in-cluster left to scale back up.

Config, delivered as environment variables:

    SCALE_ACTION      "down" or "up"
    OKE_CLUSTER_ID    OCID of the OKE cluster
    NODE_POOL_BOUNDS  JSON, keyed by node pool OCID:
                      {"ocid1.nodepool...": {"min": 2, "max": 3}}
    ADDON_NAME        add-on to patch (default "ClusterAutoscaler")

Pools absent from NODE_POOL_BOUNDS are left alone. Auth is the function's own
resource principal.
"""

import io
import json
import logging
import os

import oci
from fdk import response

NODES_KEY = "nodes"
DEFAULT_ADDON_NAME = "ClusterAutoscaler"
ACTIONS = ("down", "up")

logger = logging.getLogger(__name__)


def bounds_for(action, bounds):
    """Return the (min, max) the given action wants for one node pool."""
    if action == "down":
        return 0, 0
    return int(bounds["min"]), int(bounds["max"])


def build_nodes_value(current, pool_bounds, action):
    """Rewrite a ClusterAutoscaler `nodes` value ("min:max:poolId,...").

    Only pools present in `pool_bounds` are touched. Entries for other pools are
    passed through untouched, and managed pools missing from `current` are
    appended.
    """
    entries = []
    rewritten = set()

    for entry in (e.strip() for e in (current or "").split(",")):
        if not entry:
            continue

        parts = entry.split(":", 2)
        pool_id = parts[2] if len(parts) == 3 else None

        if pool_id is None or pool_id not in pool_bounds:
            # Malformed or not ours — leave it exactly as it is.
            entries.append(entry)
            continue

        low, high = bounds_for(action, pool_bounds[pool_id])
        entries.append(f"{low}:{high}:{pool_id}")
        rewritten.add(pool_id)

    for pool_id, bounds in pool_bounds.items():
        if pool_id not in rewritten:
            low, high = bounds_for(action, bounds)
            entries.append(f"{low}:{high}:{pool_id}")

    return ",".join(entries)


def set_autoscaler_bounds(client, cluster_id, addon_name, pool_bounds, action):
    """Patch the add-on's `nodes` config. Returns the value it now holds."""
    addon = client.get_addon(cluster_id=cluster_id, addon_name=addon_name).data
    configurations = list(addon.configurations or [])

    current = next((c.value for c in configurations if c.key == NODES_KEY), "")
    desired = build_nodes_value(current, pool_bounds, action)

    if desired == current:
        logger.info("nodes config already %s, nothing to do", desired)
        return desired

    others = [c for c in configurations if c.key != NODES_KEY]
    client.update_addon(
        cluster_id=cluster_id,
        addon_name=addon_name,
        update_addon_details=oci.container_engine.models.UpdateAddonDetails(
            configurations=others
            + [
                oci.container_engine.models.AddonConfiguration(
                    key=NODES_KEY, value=desired
                )
            ]
        ),
    )
    logger.info("updated %s nodes config: %s -> %s", addon_name, current, desired)
    return desired


def resize_pools(client, pool_bounds, action):
    """Drive each pool to its target size: 0 going down, its minimum coming back.

    Every pool is attempted even if one fails, so a single bad pool cannot keep
    the rest of the cluster asleep. Returns (sizes, errors).
    """
    sizes, errors = {}, []

    for pool_id, bounds in pool_bounds.items():
        size = bounds_for(action, bounds)[0]
        try:
            client.update_node_pool(
                node_pool_id=pool_id,
                update_node_pool_details=oci.container_engine.models.UpdateNodePoolDetails(
                    node_config_details=oci.container_engine.models.UpdateNodePoolNodeConfigDetails(
                        size=size
                    )
                ),
            )
        except Exception as exc:  # noqa: BLE001 - keep going, report at the end
            logger.exception("failed to resize node pool %s", pool_id)
            errors.append(f"{pool_id}: {exc}")
            continue

        sizes[pool_id] = size
        logger.info("node pool %s resized to %s", pool_id, size)

    return sizes, errors


def handler(ctx, data: io.BytesIO = None):
    action = os.environ.get("SCALE_ACTION", "").strip().lower()
    if action not in ACTIONS:
        raise ValueError(f"SCALE_ACTION must be one of {ACTIONS}, got {action!r}")

    cluster_id = os.environ["OKE_CLUSTER_ID"]
    addon_name = os.environ.get("ADDON_NAME") or DEFAULT_ADDON_NAME
    pool_bounds = json.loads(os.environ.get("NODE_POOL_BOUNDS") or "{}")

    signer = oci.auth.signers.get_resource_principals_signer()
    client = oci.container_engine.ContainerEngineClient({}, signer=signer)

    # Bounds first: an autoscaler that still has a node to run on must not see a
    # pool below its minimum and undo the resize that follows.
    nodes = set_autoscaler_bounds(client, cluster_id, addon_name, pool_bounds, action)
    sizes, errors = resize_pools(client, pool_bounds, action)

    if errors:
        raise RuntimeError("node pool resize failed — " + "; ".join(errors))

    return response.Response(
        ctx,
        response_data=json.dumps({"action": action, "nodes": nodes, "sizes": sizes}),
        headers={"Content-Type": "application/json"},
    )
