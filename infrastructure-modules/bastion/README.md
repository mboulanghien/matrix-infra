# Module Terraform AWS - Bastion SSM

## Description

Ce module Terraform crée un Bastion Host basé sur une instance Amazon EC2 dans AWS :

- AMI Amazon Linux 2
- Type d'instance personnalisable
- [Intégration avec SSM](https://docs.aws.amazon.com/fr_fr/systems-manager/latest/userguide/what-is-systems-manager.html) : l'instance est associée automatiquement à un profil d’instance IAM pour utiliser AWS Systems Manager (SSM) Session Manager, supprimant ainsi le besoin d'accès SSH direct
- Déploiement dans un sous-réseau public : l'instance est lancée dans un sous-réseau public spécifié avec une adresse IP publique associée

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
| [aws_iam_instance_profile.ssm_profile](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_instance_profile) | resource |
| [aws_iam_role.ssm_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy_attachment.ssm_attach](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_instance.ssm_ec2](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/instance) | resource |
| [aws_security_group.ssm_sg](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group) | resource |
| [aws_ami.amazon_linux_2](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/ami) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_env"></a> [env](#input\_env) | The name of the environment (e.g., 'dev', 'staging', 'prod'). | `string` | n/a | yes |
| <a name="input_public_subnets_id"></a> [public\_subnets\_id](#input\_public\_subnets\_id) | n/a | `list(string)` | n/a | yes |
| <a name="input_ssm_instance_type"></a> [ssm\_instance\_type](#input\_ssm\_instance\_type) | n/a | `string` | `"t2.micro"` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | The ID of the VPC where the resources will be deployed. | `string` | n/a | yes |

## Outputs

No outputs.
<!-- END_TF_DOCS -->