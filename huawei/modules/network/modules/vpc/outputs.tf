# ------------------------------------------------------------------
# Network / VPC module: outputs
# ------------------------------------------------------------------
output "vpc_id" {
  description = "ID of the created VPC."
  value       = huaweicloud_vpc.this.id
}

output "vpc_name" {
  description = "Name of the created VPC."
  value       = huaweicloud_vpc.this.name
}

output "vpc_cidr" {
  description = "CIDR block of the created VPC."
  value       = huaweicloud_vpc.this.cidr
}

output "flow_log_id" {
  description = "ID of the VPC flow log."
  value       = huaweicloud_vpc_flow_log.this.id
}

output "flow_log_group_id" {
  description = "ID of the LTS log group receiving flow logs."
  value       = huaweicloud_lts_group.flow_log.id
}

output "flow_log_stream_id" {
  description = "ID of the LTS log stream receiving flow logs."
  value       = huaweicloud_lts_stream.flow_log.id
}
