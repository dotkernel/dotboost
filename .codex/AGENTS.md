<!-- dotboost:begin -->

# Dotkernel project instructions

These instructions come from dotboost, and they apply to each task.

## Skills

The `dotkernel-*` skills in `.agents/skills/` hold the conventions of this project.
Before you do a task from this table, load the skill: read its `SKILL.md` fully.
Do not answer from general framework knowledge.

| Task | Skill |
| --- | --- |
| Find whether this is API, Admin, Frontend, Light or Queue, and what is different | `dotkernel-project-variants` |
| Create, move or rename a file, or change `src/Core/`, `ConfigProvider.php` or `config/config.php` | `dotkernel-module-structure` |
| Name a handler, a route or an authorization key, or change a `RoutesDelegator.php` | `dotkernel-handler-naming` |
| Add or change an endpoint in an API project | `dotkernel-api-endpoint` |
| Add or change an entity, a repository, an enum, a fixture or a migration | `dotkernel-doctrine-entities` |
| Add or change an InputFilter, an Input or a Form, or validate a query value | `dotkernel-input-validation` |
| Change what a handler returns: HAL, templates, redirects, pagination, errors | `dotkernel-responses` |
| Add or change an OpenAPI operation | `dotkernel-openapi` |
| Rename, remove or change something that a client uses | `dotkernel-evolution-pattern` |
| Change authentication, authorization, CORS, sessions, secrets or `config/autoload/*.global.php` | `dotkernel-security` |
| Generate a new module or class | `dotkernel-dot-maker` |
| Write or review PHP | `dotkernel-psr-standards` |
| Write, run or correct a test | `dotkernel-testing` |
| Find the cause of a 403, 404, 406, 415 or 500, or of a missing service | `dotkernel-troubleshooting` |
| Select, add or examine a package | `dotkernel-package-status` |
| Write or update a feature doc | `dotkernel-feature-docs` |
| Finish a change, or correct a failure of phpcs, phpstan or phpunit | `dotkernel-qa-gate` |
| Write prose: chat, commits, Markdown, comments, messages | `dotkernel-writing-style` |

Only the user starts a `dk-*` skill, with `$dk-<name>`.
Do not start one on your own.

## Files

Edit files with `apply_patch`, because the hooks examine each file of a patch.
Do not edit a file with a shell command such as `sed -i`, or with a script.
A QA script such as `composer cs-fix` can change files.

Do not read `.env`, `*.local.php`, `config/autoload/local.php`, `config/autoload/local.test.php` or `data/oauth/`.
These files hold secrets.

Before you change one of these files, ask the user for approval:

- `config/pipeline.php` and `config/config.php`
- `config/autoload/authorization.global.php` and `config/autoload/authorization-guards.global.php`
- `phpcs.xml`, `phpstan.neon` and `phpunit.xml`
- a file under `.github/`
- `README.md`, `CHANGELOG.md` and `SECURITY.md` in the project root

When a hook blocks an action, do not try a different spelling or a different tool.
Tell the user what is blocked, and give the command or the change.

## Dependency policy

Use this order of preference, and stop at the first match: **already in composer.lock** -> **`dotkernel/*`** -> **`laminas/*` / `mezzio/*`** -> vetted `symfony|doctrine|psr|league` package -> hand-rolled code.

- Never name a package from memory.
  Verify it against `composer.lock`, or against the `dotkernel/*` listing published at <https://www.dotkernel.com/dotkernel-packages.json>.
  Say that any other name is unverified.
- Never run `composer require` in an upstream Dotkernel repository.
  Present a proposal.
  The user decides.
- Before you suggest a package, use the `dotkernel-package-status` skill.
  This also applies to implicit suggestions: "how do I send mail from here?" is a package question.

## Feature docs

Before you add or change behaviour, examine `docs/features/` (or `documentation/features/`) for a doc about that area.
If a doc exists, read it.
After the change, update that doc.
If no doc covers the change, tell the user to run `$dk-document`.
A doc that does not agree with the code is a bug in the doc.

## QA gate

Before you say that a change is done, run `composer check`.
In a project that renders Twig templates, also run `composer twig-cs-check`.
Give the command and its result in your answer.
If a check fails, load the `dotkernel-qa-gate` skill and fix the cause.
Do not add a phpcs exclusion or a `@phpstan-ignore` to make a check pass.
Do not skip a test.

## Writing style

Write all prose in ASD-STE100 Simplified Technical English.
This includes chat answers, commit and tag messages, MR/PR descriptions, Markdown files, code comments, docblock descriptions, exception messages, CLI output and OpenAPI descriptions.
Do not apply it to the code itself: identifiers, keywords, syntax and docblock tags stay as they are.
Load the `dotkernel-writing-style` skill before you write any of this prose.

<!-- dotboost:end -->
