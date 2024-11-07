# Automatisation de l'approvisionnement de l'infrastructure pour matrix

Ce projet utilise [Terragrunt](https://terragrunt.gruntwork.io/) pour gérer une infrastructure cloud sur AWS avec des modules réutilisables. sur trois environnements différents : développement, réproduction (staging) et production. Les modules Terraform sont organisés pour être réutilisables, tandis que Terragrunt centralise la configuration, les variables et les backends pour chaque environnement. Voici la structure du projet : 

```bash
├── commitlint.config.js
├── global
│   ├── iam
│   │   └── main.tf
│   └── s3
│       └── main.tf
├── infrastructure-live
│   ├── dev
│   │   ├── env.hcl
│   │   ├── storage
│   │   │   └── main.tf
│   │   └── vpc
│   │       └── terragrunt.hcl
│   ├── production
│   ├── staging
│   └── terragrunt.hcl
├── infrastructure-modules
│   ├── eks
│   │   └── main.tf
│   ├── rds
│   │   └── main.tf
│   ├── s3
│   │   └── main.tf
│   └── vpc
│       ├── outputs.tf
│       ├── variables.tf
│       ├── versions.tf
│       └── vpc.tf
├── package.json
├── package-lock.json
└── README.md
```

## Prérequis

Avant de commencer, assurez-vous que vous avez installé Node.js et npm sur votre machine.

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

## Contributions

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

## Commandes utiles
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
terragrunt init # Initialiser (une seule fois par répertoire)
terragrunt plan # Vérifier que les ressources à créer par Terraform correspondent aux attentes
terragrunt apply # Appliquer la configuration souhaitée
terragrunt run-all <command> # Appliquer une commande Terraform sur plusieurs configurations en une seule fois
terragrunt run-all destroy # Détruire toutes les ressources appliquées dans les dossiers sous le répertoire d'exécution 
```

## Modules