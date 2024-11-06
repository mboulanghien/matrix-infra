# Automatisation de l'approvisionnement de l'infrastructure pour matrix

## Prérequis

Avant de commencer, assurez-vous que vous avez installé Node.js et npm sur votre machine.

1. **Installation des dépendances :**

    Pour installer les dépendances nécessaires au projet, exécutez la commande suivante :

    ```bash
    npm install
    ```

    Cela installera toutes les dépendances nécessaires à la gestion des commits, des versions, et des releases.
---

## Contributions

Ce projet utilise **Commitlint** et **Commitizen** pour standardiser les messages de commit. Voici les règles à suivre :

### 1. **Commitlint**

Les messages de commit doivent respecter les conventions suivantes, basées sur [Conventional Commits](https://www.conventionalcommits.org/). Ces messages sont utilisés pour générer automatiquement les changelogs et les versions lors des releases.

Exemple de message de commit valide :

`feat(db-module): ajout d'un read replica`


### 2. **Commitizen**

Utilisez **Commitizen** pour générer vos messages de commit. Cela garantit que vous respectez les conventions de message de commit de manière automatique :

```bash
npm run commit
```

### 3. Gestion des versions avec Semantic Release

Semantic Release est utilisée pour automatiser la gestion des versions de l'infrastructure. Cela permet de :

- Générer des changelogs automatiquement à chaque nouvelle version.
- Déterminer automatiquement la version (major, minor, patch) en fonction des commits.
- Publier la nouvelle version sur Gitlab.

Les règles appliquées sont : 
- Commit de type "feat" : Augmente la version mineure (par exemple, 1.2.0 → 1.3.0).
- Commit de type "fix" : Augmente la version patch (par exemple, 1.3.0 → 1.3.1).
- Commit de type "BREAKING CHANGE" : Augmente la version majeure (par exemple, 1.3.1 → 2.0.0).

Le versionnement et la gestion des releases seront automatisés lors du merge dans les branches staging et production.

### 4. Rappel des commandes utiles pour commencer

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

## Modules

todo