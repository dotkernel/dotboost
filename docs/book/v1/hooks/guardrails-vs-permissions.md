# Guardrails vs. Permissions

`guard-bash.sh` and the Bash denies in `settings.json` block the same groups of commands.
Claude Code applies a deny rule to each subcommand of a compound command.
But a prefix rule does not match short forms such as `composer req`, or options before the verb such as `composer -d app require`.
The hook finds these spellings too.

| Command | `settings.json` says | `guard-bash.sh` does |
| --- | --- | --- |
| `git rebase` | deny | blocks |
| `doctrine-migrations migrate` / `execute`, also as `migrations:migrate` / `migrations:execute` | deny | blocks |
| `fixtures:execute`, `orm:schema-tool:drop`, `orm:schema-tool:update` (through `bin/doctrine`) | deny | blocks |
| `git checkout --` | deny | blocks |
| `composer development-enable` / `-disable` | deny | blocks |
| `pip install`, `git filter-branch` | deny | blocks |
| `mkfs`, `chmod -R 777` | — | blocks |

The other `doctrine-migrations` and `bin/doctrine` commands, and the other `git checkout` commands, stay in the `ask` tier.
All the items in the `ask` tier show a prompt, as [Permissions Reference](../permissions/reference.md) describes.
These items include commits, `mysql`, and the config and QA files.

The Doctrine ORM console names the schema commands `orm:schema-tool:drop` and `orm:schema-tool:update`.
The hook looks for `schema-tool:drop` and `schema-tool:update` in the command text, and also for `schema:drop` and `schema:update`.

## Allow one of these commands again

A change in `settings.local.json` does not remove a block at the hook level.
To allow one of these commands, remove it from `deny` in `settings.json` and from `guard-bash.sh`.
Make this change on purpose, after you think about it.
Each command in this table does one of these operations:

- It changes the database.
- It writes the git history again.
- It discards work that is not committed (`git checkout --`).
- It installs packages (`pip install`).
- It changes the committed config state (`development-enable`/`-disable`).

For this reason, both layers block it.
A prompt is not sufficient, because a person can approve a prompt without attention.
