# Module Terraform AWS - Secret

## Description

Ce module Terraform configure une solution de gestion des secrets avec AWS Secrets Manager. Il permet de créer, gérer et faire pivoter automatiquement les mots de passe ou autres secrets sensibles.

> 💬 **Note importante**  
> Les secrets dont Terraform a besoin pour créer des ressources sont stockées en clair dans le state file de Terraform. Il faut donc considérer ce state file entier comme une donnée sensible à chiffrer, et dont il faut contrôler l'accès. Privilégier l'utilisation de secrets entièrement managés par aws lorsque c'est possible et proposé par un service, ce qui facilite la gestion des rotations.

<!-- BEGIN_TF_DOCS -->
## Requirements

No requirements.

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | n/a |
| <a name="provider_random"></a> [random](#provider\_random) | n/a |

## Resources

| Name | Type |
|------|------|
| [aws_iam_policy.lambda_rotation_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_role.lambda_rotation_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy_attachment.lambda_rotation_policy_attachment](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_lambda_function.rotation_lambda](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lambda_function) | resource |
| [aws_lambda_permission.allow_secretsmanager](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lambda_permission) | resource |
| [aws_secretsmanager_secret.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret) | resource |
| [aws_secretsmanager_secret_rotation.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret_rotation) | resource |
| [aws_secretsmanager_secret_version.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret_version) | resource |
| [random_password.generated_password](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_region.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/region) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_description"></a> [description](#input\_description) | A description of the secret to help identify its purpose in AWS Secrets Manager. | `string` | n/a | yes |
| <a name="input_env"></a> [env](#input\_env) | The name of the environment (e.g., 'dev', 'staging', 'prod'). | `string` | n/a | yes |
| <a name="input_lambda_handler"></a> [lambda\_handler](#input\_lambda\_handler) | The handler function in the Lambda function ZIP file that will be executed for secret rotation (e.g., 'rotate.lambda\_handler'). | `string` | n/a | yes |
| <a name="input_lambda_runtime"></a> [lambda\_runtime](#input\_lambda\_runtime) | The runtime environment for the Lambda function (e.g., 'python3.11'). | `string` | n/a | yes |
| <a name="input_lambda_zip_file"></a> [lambda\_zip\_file](#input\_lambda\_zip\_file) | The file path to the ZIP file containing the Lambda function used for secret rotation. | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | The name of the new secret to be created in AWS Secrets Manager. | `string` | n/a | yes |
| <a name="input_needrotation"></a> [needrotation](#input\_needrotation) | Indicates whether the secret requires automatic rotation. | `bool` | `false` | no |
| <a name="input_password_length"></a> [password\_length](#input\_password\_length) | The length of the password to be generated for the secret. | `number` | `20` | no |
| <a name="input_recovery_window_in_days"></a> [recovery\_window\_in\_days](#input\_recovery\_window\_in\_days) | Number of days that AWS Secrets Manager waits before it can delete the secret. This value can be `0` to force deletion without recovery or range from `7` to `30` days. | `number` | `0` | no |
| <a name="input_rotation_interval"></a> [rotation\_interval](#input\_rotation\_interval) | The rotation interval, in days, for the secret. This defines how often the secret is rotated. | `number` | `7` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_secret_arn"></a> [secret\_arn](#output\_secret\_arn) | The ARN (Amazon Resource Name) of the created secret in AWS Secrets Manager. |
| <a name="output_secret_id"></a> [secret\_id](#output\_secret\_id) | The ID of the created secret in AWS Secrets Manager. |
| <a name="output_secret_name"></a> [secret\_name](#output\_secret\_name) | The name of the created secret in AWS Secrets Manager. |
<!-- END_TF_DOCS -->