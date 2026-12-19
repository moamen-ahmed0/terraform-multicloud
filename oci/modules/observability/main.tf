# ------------------------------------------------------------------
# Observability module: resources
# ------------------------------------------------------------------

# ==================================================================
# Locals
# ==================================================================

locals {
  # Bucket names
  buckets = {
    thanos = "${local.base_name}-thanos-bucket"
    loki   = "${local.base_name}-loki-bucket"
    tempo  = "${local.base_name}-tempo-bucket"
  }

  common_tags = {
    Environment = var.environment
    Team        = "platform/infrastructure"
    ManagedBy   = "Terraform"
    Module      = "observability"
  }

  # Governance tags applied as OCI defined tags under the governance tag namespace (var.tag_namespace) when
  # use_defined_tags is true; when false no governance tags are applied.
  defined_tags = var.use_defined_tags ? { for k, v in local.common_tags : "${var.tag_namespace}.${k}" => v } : {}
}

# ==================================================================
# Data Sources
# ==================================================================

data "oci_objectstorage_namespace" "this" {
  compartment_id = var.compartment_id
}

data "oci_kms_vaults" "this" {
  compartment_id = var.compartment_id

  filter {
    name   = "display_name"
    values = ["${local.base_name}-kms-vault"]
  }
}

locals {
  vault                     = data.oci_kms_vaults.this.vaults[0]
  vault_id                  = local.vault.id
  vault_management_endpoint = local.vault.management_endpoint
}

# ==================================================================
# Observability KMS key — encrypts buckets and the credentials secret
# ==================================================================

resource "oci_kms_key" "observability" {
  compartment_id      = var.compartment_id
  display_name        = "${local.base_name}-observability-key"
  management_endpoint = local.vault_management_endpoint
  protection_mode     = "HSM"

  key_shape {
    algorithm = "AES"
    length    = 32
  }

  defined_tags = local.defined_tags
}

# Allow the Object Storage service to use the obs key (bucket encryption SAR).
resource "oci_identity_policy" "obs_kms" {
  compartment_id = var.compartment_id
  name           = "${local.base_name}-observability-kms-policies"
  description    = "Allow Object Storage to use the observability KMS key"

  statements = [
    "Allow service objectstorage-${var.region} to use keys in compartment id ${var.compartment_id} where target.key.id = '${oci_kms_key.observability.id}'",
  ]

  defined_tags = local.defined_tags

  lifecycle {
    create_before_destroy = true
  }
}

resource "time_sleep" "iam_propagation" {
  create_duration = "30s"
  depends_on      = [oci_identity_policy.obs_kms]
}

# ==================================================================
# Object Storage Buckets — thanos / loki / tempo
# ==================================================================

resource "oci_objectstorage_bucket" "this" {
  for_each = local.buckets

  compartment_id = var.compartment_id
  namespace      = data.oci_objectstorage_namespace.this.namespace
  name           = each.value

  access_type  = "NoPublicAccess"
  storage_tier = "Standard"
  versioning   = "Disabled" # thanos, loki, tempo manage the retention
  kms_key_id   = oci_kms_key.observability.id

  defined_tags = local.defined_tags

  depends_on = [time_sleep.iam_propagation]
}

# ==================================================================
# IAM — dedicated observability group / user / policy
# Thanos/Loki/Tempo can't use OKE Workload Identity (S3 SDK only),
# so they auth via OCI Customer Secret Key over the S3-compat endpoint.
# ==================================================================

resource "oci_identity_group" "observability" {
  compartment_id = var.compartment_id
  name           = "${local.base_name}-observability-group"
  description    = "S3-compat access to observability buckets (Thanos / Loki / Tempo)"
  defined_tags   = local.defined_tags

  lifecycle {
    create_before_destroy = true
  }
}

resource "oci_identity_user" "observability" {
  compartment_id = var.compartment_id
  name           = "${local.base_name}-observability-user"
  description    = "Service user for Thanos/Loki/Tempo S3-compat Object Storage access"
  email          = var.user_email
  defined_tags   = local.defined_tags
}

resource "oci_identity_user_group_membership" "observability" {
  user_id  = oci_identity_user.observability.id
  group_id = oci_identity_group.observability.id
}

resource "oci_identity_user_capabilities_management" "observability" {
  user_id = oci_identity_user.observability.id

  can_use_console_password     = false
  can_use_api_keys             = false
  can_use_auth_tokens          = false
  can_use_smtp_credentials     = false
  can_use_customer_secret_keys = true
}

resource "oci_identity_policy" "observability_buckets" {
  compartment_id = var.compartment_id
  name           = "${local.base_name}-observability-policies"
  description    = "Object Storage access for ${oci_identity_group.observability.name}, scoped to obs buckets"

  statements = [
    # Required for S3 ListBuckets — scoped to the compartment.
    "Allow group ${oci_identity_group.observability.name} to inspect buckets in compartment id ${var.compartment_id}",

    # Bucket metadata (HeadBucket, GetBucketLocation) on the 3 obs buckets.
    "Allow group ${oci_identity_group.observability.name} to read buckets in compartment id ${var.compartment_id} where any {target.bucket.name='${local.buckets.thanos}', target.bucket.name='${local.buckets.loki}', target.bucket.name='${local.buckets.tempo}'}",

    # Full object lifecycle (GET/PUT/DELETE/multipart) on the 3 obs buckets.
    "Allow group ${oci_identity_group.observability.name} to manage objects in compartment id ${var.compartment_id} where any {target.bucket.name='${local.buckets.thanos}', target.bucket.name='${local.buckets.loki}', target.bucket.name='${local.buckets.tempo}'}",
  ]

  defined_tags = local.defined_tags

  lifecycle {
    create_before_destroy = true
  }
}

# ==================================================================
# Customer Secret Key — S3-compat access/secret pair for the user.
# ==================================================================

resource "oci_identity_customer_secret_key" "observability" {
  user_id      = oci_identity_user.observability.id
  display_name = "${local.base_name}-observability-s3-csk"
}

# ==================================================================
# Vault secret — stores the S3 creds + endpoint metadata for K8s
# ==================================================================

resource "oci_vault_secret" "observability_s3" {
  compartment_id = var.compartment_id
  vault_id       = local.vault_id
  key_id         = oci_kms_key.observability.id
  secret_name    = "${local.base_name}-observability-s3-credentials"
  description    = "S3-compat credentials for Thanos / Loki / Tempo Object Storage access"

  secret_content {
    content_type = "BASE64"
    content = base64encode(jsonencode({
      access_key = oci_identity_customer_secret_key.observability.id
      secret_key = oci_identity_customer_secret_key.observability.key
      endpoint   = "https://${data.oci_objectstorage_namespace.this.namespace}.compat.objectstorage.${var.region}.oraclecloud.com"
      region     = var.region
      buckets = {
        thanos = local.buckets.thanos
        loki   = local.buckets.loki
        tempo  = local.buckets.tempo
      }
    }))
  }

  defined_tags = local.defined_tags
}

# ==================================================================
# OTel collector bearer tokens (app + backend)
# Random 48-byte tokens; rotate with `terraform taint` on the random_password.
# ==================================================================

resource "random_password" "otel_app_bearer_token" {
  length      = 48
  special     = false # plain alphanumeric — safe for `Authorization: Bearer` headers
  min_lower   = 1
  min_upper   = 1
  min_numeric = 1
}

resource "random_password" "otel_backend_bearer_token" {
  length      = 48
  special     = false
  min_lower   = 1
  min_upper   = 1
  min_numeric = 1
}

resource "oci_vault_secret" "otel_collector_app_bearer_token" {
  compartment_id = var.compartment_id
  vault_id       = local.vault_id
  key_id         = oci_kms_key.observability.id
  secret_name    = "${local.base_name}-otel-collector-app-bearer-token"
  description    = "Bearer token consumed by the application-side OTel collector ingress auth"

  secret_content {
    content_type = "BASE64"
    content = base64encode(jsonencode({
      bearer-token = random_password.otel_app_bearer_token.result
    }))
  }

  defined_tags = local.defined_tags
}

resource "oci_vault_secret" "otel_collector_backend_bearer_token" {
  compartment_id = var.compartment_id
  vault_id       = local.vault_id
  key_id         = oci_kms_key.observability.id
  secret_name    = "${local.base_name}-otel-collector-backend-bearer-token"
  description    = "Bearer token consumed by the backend-side OTel collector ingress auth"

  secret_content {
    content_type = "BASE64"
    content = base64encode(jsonencode({
      bearer-token = random_password.otel_backend_bearer_token.result
    }))
  }

  defined_tags = local.defined_tags
}

# ==================================================================
# Grafana OnCall — single bundled secret holding all 7 fields consumed by
# the OnCall engine, MariaDB, RabbitMQ, and Redis subcharts.
# ==================================================================

resource "random_password" "grafana_oncall_secret_key" {
  length      = 50
  special     = true
  min_lower   = 1
  min_upper   = 1
  min_numeric = 1
  min_special = 1
}

resource "random_password" "grafana_oncall_mirage_secret_key" {
  length      = 50
  special     = true
  min_lower   = 1
  min_upper   = 1
  min_numeric = 1
  min_special = 1
}

resource "random_password" "grafana_oncall_mysql_root" {
  length      = 32
  special     = false # avoid quoting headaches in DSNs / chart values
  min_lower   = 1
  min_upper   = 1
  min_numeric = 1
}

resource "random_password" "grafana_oncall_mysql_user" {
  length      = 32
  special     = false
  min_lower   = 1
  min_upper   = 1
  min_numeric = 1
}

resource "random_password" "grafana_oncall_rabbitmq" {
  length      = 32
  special     = false
  min_lower   = 1
  min_upper   = 1
  min_numeric = 1
}

# Erlang cookie: must be a single token of just A-Z/a-z/0-9 per RabbitMQ docs.
resource "random_password" "grafana_oncall_rabbitmq_erlang_cookie" {
  length  = 32
  special = false
  upper   = true
  lower   = true
  numeric = true
}

resource "random_password" "grafana_oncall_redis" {
  length      = 32
  special     = false
  min_lower   = 1
  min_upper   = 1
  min_numeric = 1
}

resource "oci_vault_secret" "grafana_oncall" {
  compartment_id = var.compartment_id
  vault_id       = local.vault_id
  key_id         = oci_kms_key.observability.id
  secret_name    = "${local.base_name}-grafana-oncall"
  description    = "Bundled secret for Grafana OnCall engine + MariaDB + RabbitMQ + Redis subcharts"

  secret_content {
    content_type = "BASE64"
    content = base64encode(jsonencode({
      SECRET_KEY             = random_password.grafana_oncall_secret_key.result
      MIRAGE_SECRET_KEY      = random_password.grafana_oncall_mirage_secret_key.result
      MYSQL_ROOT_PASSWORD    = random_password.grafana_oncall_mysql_root.result
      MYSQL_PASSWORD         = random_password.grafana_oncall_mysql_user.result
      RABBITMQ_PASSWORD      = random_password.grafana_oncall_rabbitmq.result
      RABBITMQ_ERLANG_COOKIE = random_password.grafana_oncall_rabbitmq_erlang_cookie.result
      REDIS_PASSWORD         = random_password.grafana_oncall_redis.result
    }))
  }

  defined_tags = local.defined_tags
}

# ==================================================================
# Grafana admin credentials — consumed by the grafana chart
# ==================================================================

resource "random_password" "grafana_admin" {
  length      = 32
  special     = false # avoid shell/URL quoting issues when operators paste it
  min_lower   = 1
  min_upper   = 1
  min_numeric = 1
}

resource "oci_vault_secret" "grafana_admin" {
  compartment_id = var.compartment_id
  vault_id       = local.vault_id
  key_id         = oci_kms_key.observability.id
  secret_name    = "${local.base_name}-grafana-admin"
  description    = "Grafana admin credentials — projected into the grafana-admin-secret via ExternalSecret"

  secret_content {
    content_type = "BASE64"
    content = base64encode(jsonencode({
      username = "admin"
      password = random_password.grafana_admin.result
    }))
  }

  defined_tags = local.defined_tags
}
