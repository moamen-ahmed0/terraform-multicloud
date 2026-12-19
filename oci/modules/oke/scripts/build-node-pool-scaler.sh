#!/usr/bin/env bash
#
# Build and push the node-pool scaler image to OCIR.
#
#   ./build-node-pool-scaler.sh            build and push the next patch version
#   ./build-node-pool-scaler.sh --latest   print the newest image in OCIR
#   ./build-node-pool-scaler.sh --check X  is image X in OCIR?
#
# Then paste the image it prints into the module and apply — a push alone does
# not deploy, because OCI pins the function to the digest it resolved at apply.
#
# Needs docker, an OCIR login, and the oci CLI (for the namespace and tag lookup):
#   docker login af-casablanca-1.ocir.io -u '<namespace>/<username>' -p '<auth token>'
#
# Override with OCI_PROFILE, OCIR_REGION, OCIR_REPO, OCIR_NAMESPACE,
# OCI_COMPARTMENT_ID, IMAGE_TAG.

set -euo pipefail

OCI_PROFILE="${OCI_PROFILE:-DEFAULT}"
OCIR_REGION="${OCIR_REGION:-af-casablanca-1}"
OCIR_REPO="${OCIR_REPO:-oke/node-pool-scaler}"

need_oci() {
  command -v oci >/dev/null 2>&1 ||
    { echo "oci CLI not found — set $1 explicitly" >&2; exit 1; }
}

if [[ -z "${OCIR_NAMESPACE:-}" ]]; then
  need_oci OCIR_NAMESPACE
  OCIR_NAMESPACE="$(oci os ns get --profile "$OCI_PROFILE" --query data --raw-output)"
fi

# Highest x.y.z in the repository; empty if the repository has none yet.
latest_tag() {
  need_oci IMAGE_TAG

  if [[ -z "${OCI_COMPARTMENT_ID:-}" ]]; then
    OCI_COMPARTMENT_ID="$(oci iam availability-domain list --profile "$OCI_PROFILE" \
      --query 'data[0]."compartment-id"' --raw-output 2>/dev/null || true)"
    [[ -n "$OCI_COMPARTMENT_ID" ]] ||
      { echo "could not resolve the tenancy — set OCI_COMPARTMENT_ID or IMAGE_TAG" >&2; exit 1; }
  fi

  oci artifacts container image list \
    --compartment-id "$OCI_COMPARTMENT_ID" \
    --repository-name "$OCIR_REPO" \
    --profile "$OCI_PROFILE" \
    --query 'data.items[].version' --raw-output 2>/dev/null |
    grep -oE '^[0-9]+\.[0-9]+\.[0-9]+$' |
    sort -t. -k1,1n -k2,2n -k3,3n |
    tail -1 || true
}

# --latest: print the newest image and stop.
if [[ "${1:-}" == "--latest" ]]; then
  TAG="$(latest_tag)"
  [[ -n "$TAG" ]] || { echo "no x.y.z tags in ${OCIR_REPO} yet" >&2; exit 1; }
  echo "${OCIR_REGION}.ocir.io/${OCIR_NAMESPACE}/${OCIR_REPO}:${TAG}"
  exit 0
fi

# --check <image>: confirm a pinned image exists before applying.
if [[ "${1:-}" == "--check" ]]; then
  PINNED="${2:?usage: $0 --check <image>}"
  WANT="${PINNED##*:}"
  need_oci OCI_COMPARTMENT_ID
  if [[ -z "${OCI_COMPARTMENT_ID:-}" ]]; then
    OCI_COMPARTMENT_ID="$(oci iam availability-domain list --profile "$OCI_PROFILE" \
      --query 'data[0]."compartment-id"' --raw-output 2>/dev/null || true)"
  fi
  if oci artifacts container image list \
    --compartment-id "$OCI_COMPARTMENT_ID" \
    --repository-name "$OCIR_REPO" \
    --profile "$OCI_PROFILE" \
    --query 'data.items[].version' --raw-output 2>/dev/null |
    grep -qx "$WANT"; then
    echo "ok: ${PINNED} exists"
    exit 0
  fi
  echo "MISSING: ${PINNED} is not in OCIR — build and push it before applying" >&2
  exit 1
fi

if [[ -z "${IMAGE_TAG:-}" ]]; then
  echo "Looking up existing tags in ${OCIR_REPO} ..."
  LATEST="$(latest_tag)"

  if [[ -z "$LATEST" ]]; then
    IMAGE_TAG="0.1.0"
  else
    IMAGE_TAG="${LATEST%.*}.$(( ${LATEST##*.} + 1 ))"
  fi
  echo "Latest tag: ${LATEST:-none} -> building ${IMAGE_TAG}"
fi

FUNCTION_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../functions/node-pool-scaler" && pwd)"
IMAGE="${OCIR_REGION}.ocir.io/${OCIR_NAMESPACE}/${OCIR_REPO}:${IMAGE_TAG}"

# Fn's build layout, in a temp context so no Dockerfile lands in the repo.
BUILD_DIR="$(mktemp -d)"
trap 'rm -rf "$BUILD_DIR"' EXIT

cp "$FUNCTION_DIR/func.py" "$FUNCTION_DIR/requirements.txt" "$BUILD_DIR/"

cat > "$BUILD_DIR/Dockerfile" <<'DOCKERFILE'
FROM fnproject/python:3.11-dev AS build-stage
WORKDIR /function
ADD requirements.txt /function/
RUN pip3 install --target /python/ --no-cache --no-cache-dir -r requirements.txt \
    && rm -fr ~/.cache/pip /tmp/* requirements.txt \
    && chmod -R o+r /python
ADD . /function/
RUN rm -fr /function/.pip_cache

FROM fnproject/python:3.11
WORKDIR /function
COPY --from=build-stage /python /python
COPY --from=build-stage /function /function
RUN chmod -R o+r /function
ENV PYTHONPATH=/function:/python
ENTRYPOINT ["/python/bin/fdk", "/function/func.py", "handler"]
DOCKERFILE

echo "Building ${IMAGE} (linux/amd64) ..."
docker build --platform linux/amd64 -t "$IMAGE" "$BUILD_DIR"

echo "Pushing ${IMAGE} ..."
docker push "$IMAGE"

DIGEST="$(docker inspect --format '{{index .RepoDigests 0}}' "$IMAGE" 2>/dev/null | cut -d@ -f2 || true)"

cat <<EOF

================================================================
 image   ${IMAGE}
 digest  ${DIGEST:-<unavailable>}
================================================================

Point the module at it — the function only picks up new code when this value
changes and Terraform applies:

  scheduled_scaling = {
    enabled = true
    image   = "${IMAGE}"
  }

Confirm what is deployed afterwards with:

  terraform output -json node_pool_scaler | jq '{image, image_digest}'
EOF
