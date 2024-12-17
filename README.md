![Gitlab Pipeline Status](https://img.shields.io/gitlab/pipeline-status/matrix7742243%2Fmatrix-infra?style=for-the-badge&label=Pipeline)
![GitLab Release](https://img.shields.io/gitlab/v/release/matrix7742243%2Fmatrix-infra?style=for-the-badge)
![GitLab Last Commit](https://img.shields.io/gitlab/last-commit/matrix7742243%2Fmatrix-infra?style=for-the-badge)
![GitLab Contributors](https://img.shields.io/gitlab/contributors/matrix7742243%2Fmatrix-infra?style=for-the-badge)

Ce projet utilise [Terragrunt](https://terragrunt.gruntwork.io/) pour gérer et déployer une infrastructure cloud sur AWS avec des modules réutilisables. sur trois environnements différents. Les modules Terraform sont organisés pour être réutilisables, tandis que Terragrunt centralise la configuration, les variables et les backends pour chaque environnement.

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

Ce projet utilise **Commitlint** et **Commitizen** pour standardiser les messages de commit.

### Commitlint

Les messages de commit doivent respecter les conventions suivantes, basées sur [Conventional Commits](https://www.conventionalcommits.org/). Ces messages sont utilisés pour générer automatiquement les changelogs et les versions lors des releases.

Exemple de message de commit valide :

`feat(db-module): ajout d'un read replica`


### Commitizen

Utilisez **Commitizen** pour générer vos messages de commit. Cela garantit que vous respectez les conventions de message de commit de manière automatique :

```bash
npm run commit
```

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

## 📒 Structure

La structure du projet suit les principales [recommandations de GruntWork](https://docs.gruntwork.io/2.0/docs/overview/concepts/infrastructure-live/). Bien qu'il soit préconisé de séparer l'implémentation des modules Terraform de leur utilisation dans des dépôts différents, ils sont ici séparés dans des dossiers différents en première approche.

```bash
├── assets # Contenus statiques
├── ci # Scripts CI/CD
├── helpers # Scripts développeurs
├── infrastructure-live # Déploiement des modules Terrraform : séparation par environnement
├── infrastructure-modules # Modules Terraform
├── CHANGELOG.md
├── commitlint.config.js
├── package.json
├── package-lock.json
└── README.md
```

### Gestion des environnements

Ce projet adopte une [gestion des environnements par dossier](https://blog.gruntwork.io/how-to-manage-multiple-environments-with-terraform-using-terragrunt-2c3e32fc60a8) plutôt que par branche, comme le [recommande Terragrunt](https://github.com/orgs/gruntwork-io/discussions/765). Cette approche a un impact direct sur le flux d'intégration et déploiement continu détaillé dans le prochain paragraphe.

### Gestion des versions

#### Semantic Release

[Semantic Release](https://github.com/semantic-release/semantic-release) est utilisée pour automatiser la gestion des versions des modules :

- Générer des changelogs automatiquement à chaque nouvelle version des. modules
- Déterminer automatiquement la version (major, minor, patch) en fonction des commits.
- Publier la nouvelle version sur Gitlab.

Les règles appliquées sont : 
- Commit de type "feat" : Augmente la version mineure (par exemple, 1.2.0 → 1.3.0).
- Commit de type "fix" : Augmente la version patch (par exemple, 1.3.0 → 1.3.1).
- Commit de type "BREAKING CHANGE" : Augmente la version majeure (par exemple, 1.3.1 → 2.0.0).

Le versionnement et la gestion des releases sont automatisés lors du merge dans la branche `main`, lorsqu'un changement est apporté aux modules.

#### Upgrades

Plusieurs types de sources peuvent être spécifiées par Terraform pour référencer un module. Les sources des modules sont ici définies par des [sources Git auxquelles sont spécifiées une révision fixe](https://developer.hashicorp.com/terraform/language/modules/sources#selecting-a-revision) avec l'argument `ref` : 

```h
terraform {
  source = "${include.envcommon.locals.base_source_url}?ref=1.0.1"
}
```

Cet argument peut référencer divers types de révisions Git, tels qu'une branche, un commit identifié par son hash (SHA-1, complet ou abrégé) ou un tag. Cette approche nous permet de verrouiller précisément la version du module utilisée dans un environnement donné, garantissant ainsi une cohérence entre les déploiements.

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

Ce projet adopte une [gestion des environnements par dossier](https://blog.gruntwork.io/how-to-manage-multiple-environments-with-terraform-using-terragrunt-2c3e32fc60a8). On peut différencier le développement des modules de leur configuration sur les différents environnements.

#### Modules

- Chaque nouvelle fonctionnalité ou correction doit être ouverte sur une branche `feature` ou `fix`.
- Une MR (Merge Request) doit être ouverte avant de fusionner les modifications sur la branche `main`.
- Après validation de la MR, la branche de développement est fusionnée sur `main`, ce qui délenche l'exécution de `semantic-release` dans le pipeline. Une nouvelle version des modules est publiée, la branche `main` est taguée.

A ce stade, aucun des environnements n'est impacté, en-dehors des étapes de test. Le paragraphe suivant décrit les étapes permettant d'utiliser une nouvelle version d'un module dans un environnement particulier.

#### Live

- Chaque nouvelle fonctionnalité ou modification (ex: utiliser la nouvelle version d'un module) doit être ouverte sur une branche `feature` ou `fix`.
- Chaque nouvelle fonctionnalité ou modification doit d'abord être promue sur l'environnement `staging` et ne doit donc concerner que le dossier `staging` correspondant.
- Une MR (Merge Request) doit être ouverte avant de fusionner les modifications sur la branche `main`.
- Après validation de la MR, la branche de développement est fusionnée sur `main`, ce qui déclenche l'exécution de la planification des changements Terraform, leur application (manuelle) et leur éventuelle destruction (manuelle).

Lorsque tous les changements sont validés sur le premier environnement, ils peuvent être promus sur l'environnement de production en suivant les mêmes étapes.

### Helpers

Sur les environnements de développement, on peut utiliser le script `helpers/check.sh` pour simuler les différentes étapes de validation statique du code exécutées par le pipeline et s'assurer que nos modifications sont conformes. Ultérieurement, des hooks Git pourraient éventuellement être utilisés pour automatiser ces vérifications sur les environnements de développement.

## 💾 Remote state

Terragrunt gère [l'état de l'infrastructure Terraform](https://developer.hashicorp.com/terraform/language/state) en utilisant un backend S3 combiné à un verrouillage (locking) DynamoDB. Ce mécanisme permet à plusieurs utilisateurs ou processus d'accéder à la même infrastructure de manière sécurisée et d'éviter les modifications simultanées.

Afin d'éviter de devoir réécrire la même configuration de ce backend dans chaque fichier `terragrunt.hcl` de notre dossier `infrastructure-live`, Terragrunt propose de définir l'intrégralité de la configuration relative au backend dans un fichier racine `terragrunt.hcl`. De cette façon, Terragrunt se charge, entre autres, de la création des ressources nécessaires (S3, DynamoDB) grâce au bloc `remote_state`. Se référer à la [documentation officielle](https://terragrunt.gruntwork.io/docs/features/keep-your-remote-state-configuration-dry/) pour plus d'infos sur la totalité des fonctionnalités apportées par Terragrunt sur la gestion de l'état distant.

## 📂 Modules Terraform

Chaque module Terraform est documenté de façon séparée par un `README.md` à sa racine :

- [Module VPC](infrastructure-modules/vpc/README.md)
- [Module EKS](infrastructure-modules/eks/README.md)
- [Module EFS](infrastructure-modules/efs/README.md)
- [Module RDS](infrastructure-modules/rds/README.md)
- [Module Bastion](infrastructure-modules/bastion/README.md)
- [Module Twingate](infrastructure-modules/twingate/README.md)

La documentation de chaque module peut être générée, si besoin, en s'appuyant sur [terraform docs](https://terraform-docs.io/) depuis la racine du module : 

```bash
docker run --rm --volume "$(pwd):/terraform-docs" -u $(id -u) quay.io/terraform-docs/terraform-docs:0.19.0 markdown --output-file README.md --output-mode inject --hide requirements --hide modules /terraform-docs
```

