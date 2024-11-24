[![Pipeline status](https://gitlab.com/matrix7742243/matrix-infra/badges/main/pipeline.svg)](https://gitlab.com/matrix7742243/matrix-infra/-/pipelines) [![Last release](https://gitlab.com/matrix7742243/matrix-infra/badges/main/pipeline.svg)](https://gitlab.com/matrix7742243/matrix-infra/-/releases)

Ce projet utilise [Terragrunt](https://terragrunt.gruntwork.io/) pour gérer une infrastructure cloud sur AWS avec des modules réutilisables. sur trois environnements différents. Les modules Terraform sont organisés pour être réutilisables, tandis que Terragrunt centralise la configuration, les variables et les backends pour chaque environnement : 

```bash
├── assets
│   └── rotate_secret.zip
├── commitlint.config.js
├── infrastructure-live
│   ├── backend.tf
│   ├── dev
│   ├── production
│   ├── provider.tf
│   ├── staging
│   ├── terragrunt.hcl
│   └── versions.tf
├── infrastructure-modules
│   ├── eks
│   ├── iam
│   ├── rds
│   ├── s3
│   ├── secret
│   └── vpc
├── package.json
├── package-lock.json
└── README.md
```

## 📢 Prérequis

Avant de commencer, assurez-vous d'avoir installé Node.js et npm sur votre machine.

### Installation des dépendances

Pour installer les dépendances nécessaires au projet, exécutez la commande suivante :

```bash
npm install
```
Cela installera toutes les dépendances nécessaires à la gestion des commits, des versions, et des releases.

### Installation de Terraform

Pour installer Terraform, suivre les [instructions issues de la documentation officielle](https://developer.hashicorp.com/terraform/tutorials/aws-get-started/install-cli)

### Installation de Terragrunt

Pour installer Terragrunt, suivre les [instructions issues de la documentation officielle](https://terragrunt.gruntwork.io/docs/getting-started/install/)

### Extensions VSCode

Une liste d'[extensions recommandées](https://code.visualstudio.com/docs/editor/extension-marketplace#_workspace-recommended-extensions) pour VSCode peuvent être trouvées dans le dossier `.vscode`. VSCode proposera de les installer automatiquement lors de la première ouverture du workspace.

## 💻 Contributions

Ce projet utilise **Commitlint** et **Commitizen** pour standardiser les messages de commit. Voici les règles à suivre :

### Commitlint

Les messages de commit doivent respecter les conventions suivantes, basées sur [Conventional Commits](https://www.conventionalcommits.org/). Ces messages sont utilisés pour générer automatiquement les changelogs et les versions lors des releases.

Exemple de message de commit valide :

`feat(db-module): ajout d'un read replica`


### Commitizen

Utilisez **Commitizen** pour générer vos messages de commit. Cela garantit que vous respectez les conventions de message de commit de manière automatique :

```bash
npm run commit
```

### Gestion des versions avec Semantic Release

Semantic Release est utilisée pour automatiser la gestion des versions de l'infrastructure. Cela permet de :

- Générer des changelogs automatiquement à chaque nouvelle version.
- Déterminer automatiquement la version (major, minor, patch) en fonction des commits.
- Publier la nouvelle version sur Gitlab.

Les règles appliquées sont : 
- Commit de type "feat" : Augmente la version mineure (par exemple, 1.2.0 → 1.3.0).
- Commit de type "fix" : Augmente la version patch (par exemple, 1.3.0 → 1.3.1).
- Commit de type "BREAKING CHANGE" : Augmente la version majeure (par exemple, 1.3.1 → 2.0.0).

Le versionnement et la gestion des releases seront automatisés lors du merge dans les branches staging et production.

## 👀 Commandes utiles
- Installation des dépendances : 

```bash
npm run install
```

- Commit

```bash
npm run commit
```

- Vérifier la version

```bash
npm run version
```

- Dry release

```bash
npm run release:dry-run
```

- Terragrunt

```bash
terragrunt validate # Validation de la configuration
terragrunt init # Initialiser (une seule fois par répertoire)
terragrunt plan # Vérifier que les ressources à créer par Terraform correspondent aux attentes
terragrunt apply # Appliquer la configuration souhaitée
terragrunt run-all <command> # Appliquer une commande Terraform sur plusieurs configurations en une seule fois
terragrunt run-all destroy # Détruire toutes les ressources appliquées dans les dossiers sous le répertoire d'exécution 
```


## 🦊 CI/CD

### Etapes

- check : analyse statique (définie dans `ci/check.gitlab-ci.yml`) de la qualité du code.
    - [Terraform fmt](https://developer.hashicorp.com/terraform/cli/commands/fmt)
    - [tflint](https://github.com/terraform-linters/tflint)
    - [trivy](https://github.com/aquasecurity/trivy)
- validate : valide les fichiers Terraform dans tous les modules.
- plan : génère un plan d’infrastructure basé sur les modifications apportées au code.
- release: préparation de la prochaine release (définie dans `ci/release.gitlab-ci.yml`) par [semantic-release](https://github.com/semantic-release/semantic-release)
- apply : applique les modifications validées par le plan.
- destroy : détruit les ressources déployées si besoin.

### Workflow

- Chaque push délenche les étapes `check` et `validate`.
- L'étape `plan` est manuelle pour les branches `main` et `staging`, automatique pour la branche `production`.
- Les étapes `apply` et `destroy` sont systématiquement manuelles.
- La release n'est préparée qu'après merge request de la branche `staging` sur la branche `production`. Dans ce cas : 
    - Les étapes d'analyse statique sont exécutées.
    - La prochaine version est déterminée par `semantic-release`, et la branche `production` est taguée par ce numéro de version.
    - Le tag déclenche la suite du pipeline : `plan` et `apply`.

### Helper

Sur les environnements de développement, on peut utiliser le script `helpers/check.sh` pour simuler les différentes étapes de validation statique du code- du pipeline et s'assurer que nos modifications sont conformes.

Ultérieurement, des hooks Git pourraient éventuellement être utilisés pour automatiser ces vérifications sur les environnements de développement.


## 💾 Remote state

Terragrunt gère [l'état de l'infrastructure Terraform](https://developer.hashicorp.com/terraform/language/state) en utilisant un backend S3 combiné à un verrouillage (locking) DynamoDB. Ce mécanisme permet à plusieurs utilisateurs ou processus d'accéder à la même infrastructure de manière sécurisée et d'éviter les modifications simultanées.

Afin d'éviter de devoir réécrire la même configuration de ce backend dans chaque fichier `terragrunt.hcl` de notre dossier `infrastructure-live`, Terragrunt propose de définir l'intrégralité de la configuration relative au backend dans un fichier racine `terragrunt.hcl`. De cette façon, Terragrunt se charge, entre autres, de la création des ressources nécessaires (S3, DynamoDB) grâce au bloc `remote_state`. Se référer à la [documentation officielle](https://terragrunt.gruntwork.io/docs/features/keep-your-remote-state-configuration-dry/) pour plus d'infos sur la totalité des fonctionnalités apportées par Terragrunt sur la gestion de l'état distant.

## 📂 Modules Terraform

### VPC

Le module `vpc` se propose d'approvisionner : 
- Un VPC
- Des sous-réseaux répartis sur deux zones de disponibilités (AZ) :
    - Deux sous-réseaux publics et une table de routage associée permettant de diriger le trafic sortant vers une [Internet Gateway](https://docs.aws.amazon.com/vpc/latest/userguide/VPC_Internet_Gateway.html)
    - Quatre sous-réseaux privés (eks + db) et deux tables de routage associées (une par zone de disponibilité) permettant de drigier le trafic sortant ver une NAT Gateway.
- Une Internet Gateway
- Deux NAT Gateway (une par AZ sur chaque sous-réseau public) auxquelles sont associées une adresse [IP élastique](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/elastic-ip-addresses-eip.html)
- Un [VPC Endpoint](https://docs.aws.amazon.com/whitepapers/latest/aws-privatelink/what-are-vpc-endpoints.html)

### RDS Aurora

Ce module Terraform configure un cluster Amazon Aurora PostgreSQL avec une gestion automatique des secrets, un [proxy RDS](https://aws.amazon.com/fr/rds/proxy/) pour la gestion des connexions, et une configuration du contrôle des accès réseau : 

- Cluster Aurora PostgreSQL (`aws_rds_cluster`) : 
    - Sauvegarde et récupération automatique (fenêtre de sauvegarde personnalisée).
    - Mot de passe du compte administrateur géré automatiquement par AWS Secrets Manager.
    - Options de haute disponibilité via la configuration des zones de disponibilité.
    - Instances RDS de type writer et reader.

- RDS Proxy (`aws_db_proxy`) :
    - Authentification basée sur AWS Secrets Manager pour le mot de passe administrateur.
    - Configuration de pooling des connexions.

- Rôle IAM (`aws_iam_role` et `aws_iam_role_policy_attachment`) créé pour autoriser le proxy RDS à lire et mettre à jour les secrets dans AWS Secrets Manager.

- Security Groups :
    - Aurora Security Group (`aws_security_group.aurora_sg`) : limite l'accès direct au cluster Aurora en autorisant uniquement les connexions depuis le proxy.
    - Proxy Security Group (`aws_security_group.aurora_proxy_sg`) : autorise le trafic PostgreSQL (port 5432) depuis des sources externes, comme un cluster EKS.

### Secret

Ce module Terraform crée et gère des secrets dans [AWS Secrets Manager](https://aws.amazon.com/fr/secrets-manager/) :

- Génération du mot de passe : le module crée un mot de passe aléatoire à l’aide de random_password, avec des options de personnalisation telles que la longueur (password_length).
- Création du secret : un secret est créé (`aws_secretsmanager_secret`) et initialisé avec le mot de passe généré.
- Versionnage : une version du secret est ajoutée (`aws_secretsmanager_secret_version`) ; elle stocke le mot de passe généré sous la clé password.
- Rotation automatique : si elle est activée (`needrotation = true`), le module crée une fonction Lambda pour gérer la rotation du secret. Cette dernière est configurée pour se déclencher automatiquement selon un intervalle défini.

> 💬 **Note importante**  
> - Les secrets dont Terraform a besoin pour créer des ressources sont stockées en clair dans le state file de Terraform. Il faut donc considérer ce state file entier comme une donnée sensible à chiffrer, et dont il faut contrôler l'accès.
> - Privilégier l'utilisation de secrets entièrement managés par aws lorsque c'est possible et proposé par un service, ce qui facilité la gestion des rotations.