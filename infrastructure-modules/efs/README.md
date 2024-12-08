# Module Terraform AWS - EFS avec Mount Targets

## Description

Ce module Terraform configure un [Elastic File System (EFS)](https://aws.amazon.com/fr/efs/) sur AWS, accompagné de **deux Mount Targets** dans des sous-réseaux spécifiques, afin de fournir un stockage partagé hautement disponible et évolutif. Il est utilisé afin de stocker les fichiers médias (fichiers, photos, vidéos) du serveur Synapse.

<!-- BEGIN_TF_DOCS -->
## Requirements

No requirements.

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | n/a |

## Resources

| Name | Type |
|------|------|
| [aws_efs_file_system.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/efs_file_system) | resource |
| [aws_efs_mount_target.zone_a](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/efs_mount_target) | resource |
| [aws_efs_mount_target.zone_b](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/efs_mount_target) | resource |
| [aws_security_group.allow_nfs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_env"></a> [env](#input\_env) | The name of the environment (e.g., 'dev', 'staging', 'prod'). | `string` | n/a | yes |
| <a name="input_private_subnets_eks_id"></a> [private\_subnets\_eks\_id](#input\_private\_subnets\_eks\_id) | A list of private subnet IDs where EKS cluster is deployed. | `list(string)` | n/a | yes |
| <a name="input_vpc_cidr_block"></a> [vpc\_cidr\_block](#input\_vpc\_cidr\_block) | The CIDR block associated with the VPC (e.g., '10.0.0.0/16'). | `string` | n/a | yes |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | The ID of the VPC where the resources will be deployed. | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_aws_efs_file_system_id"></a> [aws\_efs\_file\_system\_id](#output\_aws\_efs\_file\_system\_id) | The ID of the created EFS (Elastic File System) in AWS. |
| <a name="output_zone_a_mount_target_id"></a> [zone\_a\_mount\_target\_id](#output\_zone\_a\_mount\_target\_id) | The Mount Target ID for Availability Zone A in the EFS setup. |
| <a name="output_zone_b_mount_target_id"></a> [zone\_b\_mount\_target\_id](#output\_zone\_b\_mount\_target\_id) | The Mount Target ID for Availability Zone B in the EFS setup. |
<!-- END_TF_DOCS -->