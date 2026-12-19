# ------------------------------------------------------------------
# OKE module: outputs
# ------------------------------------------------------------------

output "cluster_id" {
  description = "OKE cluster OCID (for oci ce node-pool list, autoscaler, OCI Native Ingress Controller values.yaml cluster_id, etc.)."
  value       = module.oke.cluster_id
}

output "compartment_id" {
  description = "Same as compartment_id; use for OCI Native Ingress Controller Helm values (compartment_id)."
  value       = var.compartment_id
}

output "region" {
  description = "OCI region identifier (e.g. af-casablanca-1); use for NIC values.yaml region."
  value       = var.region
}

output "cluster_endpoints" {
  description = "Kubernetes API public/private endpoints."
  value       = module.oke.cluster_endpoints
}

output "worker_pool_ids" {
  description = "Map of scope name to node pool OCID. Used by Cluster Autoscaler --nodes=min:max:<pool_id> args."
  value       = module.oke.worker_pool_ids
}

output "worker_ssh_secret_name" {
  description = "Name of the Vault secret holding the worker-node SSH private key. Fetch with: oci vault secret-bundle get-secret-bundle-by-name."
  value       = oci_vault_secret.worker_ssh.secret_name
}

output "node_pool_scaler" {
  description = "Scheduled worker scaling: the deployed scaler image tag, function and schedule OCIDs for manual invokes and schedule status. Empty when scheduled_scaling.enabled is false."
  value = {
    image     = try(oci_functions_function.node_pool_scaler["up"].image, null)
    functions = { for action, fn in oci_functions_function.node_pool_scaler : action => fn.id }
    schedules = { for action, schedule in oci_resource_scheduler_schedule.node_pool_scaler : action => schedule.id }
  }
}

output "nsg_ids" {
  description = "Map of the OKE-managed NSG OCIDs (cp, workers, pods, pub_lb, int_lb). Use as NSG-to-NSG rule sources in other stacks, e.g. allow only workers/pods to reach a database NSG."
  value = {
    cp      = module.oke.control_plane_nsg_id
    workers = module.oke.worker_nsg_id
    pods    = module.oke.pod_nsg_id
    pub_lb  = module.oke.pub_lb_nsg_id
    int_lb  = module.oke.int_lb_nsg_id
  }
}
