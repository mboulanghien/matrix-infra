# Module Terraform Twingate - Connectors

## Description

Ce module Terraform configure et déploie un connecteur Twingate sur un réseau Twingate donné. Il crée également un secret AWS Secrets manager contenant les informations de connexion du connecteur Twingate.

<!-- BEGIN_TF_DOCS -->
## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | n/a |
| <a name="provider_twingate"></a> [twingate](#provider\_twingate) | n/a |

## Resources

| Name | Type |
|------|------|
| [aws_secretsmanager_secret.twingate_connector_tokens](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret) | resource |
| [aws_secretsmanager_secret_version.twingate_connector_tokens](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret_version) | resource |
| [twingate_connector.aws_connector](https://registry.terraform.io/providers/hashicorp/twingate/latest/docs/resources/connector) | resource |
| [twingate_connector_tokens.aws_connector_tokens](https://registry.terraform.io/providers/hashicorp/twingate/latest/docs/resources/connector_tokens) | resource |
| [aws_secretsmanager_secret.twingate_token](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/secretsmanager_secret) | data source |
| [aws_secretsmanager_secret_version.twingate_token_version](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/secretsmanager_secret_version) | data source |
| [twingate_remote_network.main](https://registry.terraform.io/providers/hashicorp/twingate/latest/docs/data-sources/remote_network) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_env"></a> [env](#input\_env) | The name of the environment (e.g., 'dev', 'staging', 'prod'). | `string` | n/a | yes |
| <a name="input_twingate_api_token"></a> [twingate\_api\_token](#input\_twingate\_api\_token) | The Twingate api token secret name - aws secrets manager | `string` | `"twingate/token"` | no |
| <a name="input_twingate_network"></a> [twingate\_network](#input\_twingate\_network) | The Twingate network where to deploy connectors | `string` | `"matrixdatascientest"` | no |
| <a name="input_twingate_remote_network"></a> [twingate\_remote\_network](#input\_twingate\_remote\_network) | The Twingate remote network where to deploy connectors | `string` | `"aws-eks"` | no |

## Outputs

No outputs.
<!-- END_TF_DOCS -->