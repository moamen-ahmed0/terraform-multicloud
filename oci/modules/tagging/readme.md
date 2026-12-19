## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_oci"></a> [oci](#requirement\_oci) | >= 10.0.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_oci"></a> [oci](#provider\_oci) | >= 10.0.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [oci_identity_tag.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_tag) | resource |
| [oci_identity_tag_namespace.this](https://registry.terraform.io/providers/oracle/oci/latest/docs/resources/identity_tag_namespace) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_compartment_id"></a> [compartment\_id](#input\_compartment\_id) | Compartment OCID where the tag namespace is created. Typically the tenancy (root) compartment so tags are usable everywhere. | `string` | n/a | yes |
| <a name="input_tag_namespace"></a> [tag\_namespace](#input\_tag\_namespace) | Name of the governance tag namespace to create. Other modules use the same value as their tag\_namespace. | `string` | `"governance"` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_namespace"></a> [namespace](#output\_namespace) | Name of the governance tag namespace. Pass this to other modules as their `tag_namespace` variable. |
| <a name="output_namespace_id"></a> [namespace\_id](#output\_namespace\_id) | OCID of the governance tag namespace. |
| <a name="output_tag_ids"></a> [tag\_ids](#output\_tag\_ids) | Map of tag key name => tag definition OCID (namespace.key). |
