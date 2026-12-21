---
name: dotkernel-module-structure
description: >
  Use when you create, move or rename a file in a Dotkernel project, change code under
  src/Core/, or decide whether code belongs in an application module or the shared Core layer.
  This includes a new Handler, Service, Collection, Form, InputFilter, Input, Entity, Repository,
  Enum, DBAL type, Command, Middleware, ConfigProvider or RoutesDelegator, a module registration
  in config/config.php and composer.json autoload, and the questions "where does this go" and
  "why is this class not found". Also use for git submodule mechanics (.gitmodules, git
  submodule add/init/update, commits inside src/Core) and for questions about sharing code
  between Dotkernel projects on one database.
---

# Module structure and the shared Core layer

```text
Applies to
  Projects:  - Dotkernel API
             - Dotkernel Admin
  Packages:  - none
```

First, identify the variant (`dotkernel-project-variants`).
The stock API and Admin use the two-layer split below.
The artefacts in a module are different between the API and the Admin.
Frontend keeps entities in its own modules.
Light has no persistence.
Queue is one flat `Queue\` namespace.
None of these three has a `Core` layer.

## The two layers

| Layer | Namespace | Path | Contains |
| --- | --- | --- | --- |
| Application module | `<App>\<Module>\` | `src/<Module>/src/` | Code for HTTP and CLI |
| Shared core module | `Core\<Module>\` | `src/Core/src/<Module>/src/` | Persistence and the shared domain |

`<App>` is the root namespace of the project: `Api` or `Admin`.
`Core` is designed as a git submodule that the projects on one database share (see *The shared Core layer* below).
**No code in `Core` can depend on a project namespace.**

**Golden rule: only Core manages database entities.**

### Which layer?

| Artefact | Layer |
| --- | --- |
| Handler, RoutesDelegator, Collection, Form, InputFilter, Input, Service, ServiceInterface, OpenAPI | Application module |
| Entity, Repository, Enum, DBAL type, EventListener, Fixture, Migration, shared Message catalogue | `Core` |
| Middleware, Attribute, Exception, Guard, Template helper | The `App` module of the project (cross-cutting) |
| CLI Command | The application module if the command is for one feature. `Core\App\Command` if it is for the infrastructure. |
| ConfigProvider | **Both**: one for each module, in each layer |

A service imports `Core\<Module>\Entity\X`.
Never do the reverse.

A typical feature is in the two layers:

```text
src/Core/src/Book/src/Entity/Book.php               ← schema, invariants, accessors
src/Core/src/Book/src/Repository/BookRepository.php ← query builders
src/Book/src/Service/BookService.php                ← use-case orchestration
src/Book/src/Handler/Book/…Handler.php              ← HTTP / presentation
```

## The shared Core layer

The headless platform of Dotkernel is a set of projects on one database.
An API is the root, and an Admin for management is optional.
The arrangement is flexible.
For example, two APIs and one Admin is also a valid arrangement.

`src/Core` is the codebase that these projects share.
Thus, one change to a shared entity or service goes to all projects, and you do not copy it into each project.
The stock API and Admin include the same `Core` modules: `Admin`, `App`, `Security`, `Setting`, `User`.
A derived project can use `Core`, but do not assume that it does.

In API and Admin, `src/Core` is an ordinary module.
Its design makes it the start point for an extraction into a git submodule.
**Use it as if it is a submodule already.**

### Rules for Core code

The two rules in bold in *The two layers* apply first.
These rules also apply:

1. **Core contains no presentation code.**
   Do not put HTTP request structures, HAL or forms in Core.
   If a Core service must report a failure, throw a Core exception or return null.
   Then let the application layer translate it.
2. **All other projects can use anything in Core.**
   Before you change a Core signature, find out if the change breaks the other projects.
   Prefer changes that only add.
   Deprecate, do not rename.
3. **Not all code that looks shared belongs in Core.**
   When only one project uses some logic, keep it in the module of that project.
   Core is for code that is really common.
4. Tools **generate** the migration directories under Core.
   Never edit them by hand.

### Rules for an agent that changes Core

- Before you edit Core, state that the change affects more than one project.
  Name the projects that probably use the changed code.
- A schema change needs a migration.
  Generate the migration, do not write it.
  **Every project on that database must apply it.**
- A schema-validation CI job finds differences between entities and migrations.
- `git submodule` and `git push` are in the deny tier.
  The `guard-bash.sh` hook refuses them, with or without approval.
  Never try to run them.
  Give the user the exact commands to run.
- `git add` and `git commit` ask for approval.
  Run them only when the user asks for the commit.
- If `.gitmodules` exists, do not stage changes to Core content from the parent repository.
  These changes belong to the history of the submodule.
  For the commands, see *Core as a git submodule* below.

### Why this design

- The projects stay consistent.
- You fix a bug in one place.
- Developers can share the work without many merge conflicts.
- New developers learn the platform more easily.
- The platform grows when you add projects that all use the same model from Core.

## Canonical module layout

The shared skeleton:

```text
src/<Module>/src/
├── Handler/<Resource>/…            one folder for each resource, nested for sub-resources
├── InputFilter/
│   ├── Input/…Input.php
│   └── {Create,Update}<X>InputFilter.php
├── Service/
│   ├── <X>Service.php
│   └── <X>ServiceInterface.php
├── ConfigProvider.php
└── RoutesDelegator.php

src/Core/src/<Module>/src/
├── Entity/<X>.php
├── Repository/<X>Repository.php
├── Enum/<X>StatusEnum.php
├── DBAL/Types/<X>StatusEnumType.php
└── ConfigProvider.php
```

The variants add these files to the application module:

- **API**: `Collection/<X>Collection.php`, `OpenAPI.php`
- **Admin**: `Form/<X>Form.php`, and templates under `src/<Module>/templates/<module>/`

The handler folders follow the URL.
For example, the handler for the route `/user/{id}/avatar` is in `Handler/User/Avatar/`.

## Wiring a new module — do all four steps, or the module does nothing and gives no error

1. Give the user the entries for `autoload.psr-4` in `composer.json`: `"<App>\\Book\\": "src/Book/src/"` and `"Core\\Book\\": "src/Core/src/Book/src/"`.
   **A deny rule and `guard-protected-paths.sh` block each edit to `composer.json`, so the user adds the entries.**
   Then the user runs `composer dump-autoload`.
2. In `config/config.php`, add the two `ConfigProvider::class` entries to the Dotkernel modules block, in alphabetical order.
3. In the `ConfigProvider` of the module, fill `dependencies` (factories, delegators, aliases).
   Also add the other config that the variant needs.
   This is the HAL `MetadataMap` for the API, `templates` for templated projects, and `doctrine.types` for enum columns.
4. In the authorization config, add an entry for each new route name.
   API: `config/autoload/authorization.global.php`.
   When an entry is missing, the API denies the route.
   Admin: `config/autoload/authorization-guards.global.php`.
   When an entry is missing, the Admin route is **open to everyone**, because the guards use `POLICY_ALLOW`.

Production caches the config.
After a config change, run the cache-clear script of the repository (frequently `composer clear-config-cache`).

## ConfigProvider contract

```php
public function __invoke(): array
{
    return [
        'dependencies' => $this->getDependencies(),
        // API:    MetadataMap::class => $this->getHalConfig(),
        // Admin:  'templates'        => $this->getTemplates(),
    ];
}
```

- `delegators`: in the API, each handler maps to the handler delegator factory of the repository.
  Admin handlers have no delegator entry.
  In the Admin, `delegators` holds only `Application::class => [RoutesDelegator::class]` and the form delegators.
- `factories`: each handler and each concrete service maps to `AttributedServiceFactory::class`.
- `aliases`: `BookServiceInterface::class => BookService::class`.

Sort these arrays in alphabetical order, and align `=>`.
phpcs makes the alignment mandatory.

## Other paths

| Path | Purpose |
| --- | --- |
| `config/autoload/*.global.php` | Committed defaults |
| `config/autoload/*.local.php` | Secrets that git ignores. Only the `.dist` templates are committed. |
| `config/pipeline.php` | The order of the PSR-15 middleware |
| `config/routes.php` | Thin. The real routes are in the `RoutesDelegator` of each module. |
| `bin/` | CLI entry points |
| `test/Unit/`, `test/Functional/` | Namespaces as `autoload-dev` defines them |
| `documentation/` | Project docs (CLI command docs, a generated `openapi.json`, Postman collections), if the directory exists. The stock API has one. Derived projects are different, so check. |
| Any Doctrine migrations directory | **Generated**. Never edit these files by hand. |

## Checklist for a new artefact

- [ ] The namespace matches the directory exactly (PSR-4, case-sensitive).
- [ ] The Entity and the Repository are in `Core` (API and Admin) or in the module that owns them (Frontend).
  All code that faces the request is in the application module.
- [ ] A change to Core is announced to the user, with the projects that it can affect.
- [ ] The artefact is registered in the `ConfigProvider` of the module.
  API handlers need a factory **and** a delegator.
  Admin handlers need a factory.
- [ ] The route is declared in `RoutesDelegator`, and the authorization entry is added.
- [ ] The presentation is registered: HAL metadata (API) or the template path (templated project).
- [ ] The `OpenAPI.php` operation is added, if this project publishes OpenAPI.
- [ ] A test is added.

## Core as a git submodule

No Dotkernel project includes `.gitmodules` by default.
The file exists only after you move Core into its own repository.
Claude cannot run `git submodule` or `git push`, so give these commands to the user.

To create the submodule, create a new git repository for the Core code.
Then, from the project root, run:

```bash
git submodule add <url> src/Core
```

Git writes `.gitmodules`.
This file maps the URL to the local path, so that git can clone, update and track the submodule.
**Before you add the submodule to a second project, delete the existing `src/Core` directory.**

To clone a project that has a submodule:

```bash
git submodule init
git submodule update
# or: git clone --recurse-submodules <url>
```

To commit Core changes, work **from inside the submodule directory**, because it is its own repository:

```bash
cd src/Core
git add .
git commit -m "…"
git push
```

Then, in the parent repository, commit the updated submodule pointer:

```bash
cd ../..
git add src/Core
git commit -m "Bump Core submodule"
```

The usual failure is to skip that second step.
Then other developers pull and still get the old Core.
