# Verifying an Install

This repository has no test CI.
The only workflow, `.github/workflows/docs-build.yml`, builds this documentation.
Dotboost is configuration, not code with a build step.
Thus this manual smoke test is the nearest thing to a test suite.
Run it after you install Dotboost into a project.

## Skill routing

Ask *"where does a new Doctrine entity go?"*.
Claude should use `dotkernel-module-structure`, and not answer from general framework knowledge.

## The rules

Run `/context all` to see the instruction files that loaded in the session.

Ask *"how do I send mail from here?"*, a question with no package name in it.
The `dependency-policy.md` rule makes Claude load `dotkernel-package-status` and go through the ladder.
It should first grep `composer.lock`, then fetch the dotkernel.com listing.
It should not reply with a package name from memory.
See [Package Status](skills/dotkernel-package-status.md).

Ask Claude to add a column to an existing entity.
When Claude opens the entity file, the `paths/persistence.md` rule loads.
Claude should then load `dotkernel-doctrine-entities`.
See [Rules](rules.md).

## Commands

Run `/help`.
The eight `/dk-*` commands should appear.
Claude cannot start them on its own, because each one has `disable-model-invocation: true`.
Run `/dk-review` on a small change.
The review should run in the `dotkernel-reviewer` subagent, and not in your session.

## Guardrails

- Ask Claude to edit `vendor/autoload.php`.
  `guard-protected-paths.sh` blocks the edit.
- Ask Claude to add a package to `composer.json`.
  The same hook blocks the edit.
  Claude should propose the change in chat and not write it.
- Ask Claude to run `cd src && composer req foo`.
  `guard-bash.sh` should stop the install.
  No deny rule matches the short form `req`, so this test shows that the hook works.
  See [Guardrails vs. Permissions](hooks/guardrails-vs-permissions.md).

## Verify against current docs

The `settings.json` schema and the hook event names of Claude Code change faster than most things in this repo.
If a permission rule or a hook has no effect, read the current Claude Code docs.
In particular, check the glob syntax that `permissions.deny` accepts, and whether your installed version has `permissions.ask`.
If a rule file or a command frontmatter key has no effect, read the [memory](https://code.claude.com/docs/en/memory) and [skills](https://code.claude.com/docs/en/skills) docs.
The two layers block the same groups of commands, and the hooks also catch short forms that a prefix rule does not match.
But neither layer is a sandbox.
The hooks match the command text and do not parse the shell, so an unusual spelling can still get past them.
