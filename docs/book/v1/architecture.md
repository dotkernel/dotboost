# Architecture Overview

The central file of Dotboost is `.claude/settings.json`.
It registers the hooks, sets the permission tiers, and configures the status line.
It does not set personal preferences (permission mode, theme, TUI, spinner verbs).
Each developer sets them in their own `settings.local.json`, and `settings.local.json.example` contains a sample.
Outside this file, the payload has no wiring.
Claude Code finds rules, skills, commands and subagents from their directory location only.

## The five artifact types

| Type | Where it lives | How it activates |
| --- | --- | --- |
| Hook | `.claude/hooks/*.sh` | `settings.json` registers it for a lifecycle event (`SessionStart`, `PreToolUse`, `PostToolUse`). It always runs when its event and matcher fire. |
| Rule | `.claude/rules/dotboost/*.md` | Claude Code loads a rule without `paths:` frontmatter at the start of each session. It loads a rule with `paths:` frontmatter when Claude reads, writes or edits a file that matches. |
| Skill | `.claude/skills/*/SKILL.md` | Claude Code loads it automatically when its `description:` frontmatter matches the current task of the conversation, or when a rule tells Claude to load it. There is no routing table. |
| Command | `.claude/commands/*.md` | You start it explicitly by name, for example `/dk-review`. Its `disable-model-invocation: true` frontmatter stops Claude from starting it. |
| Subagent | `.claude/agents/*.md` | A command starts it, or Claude starts it by its own decision. For example, `/dk-review` runs in `dotkernel-reviewer`. |

This is important because the five types fail in different ways.
When `settings.json` does not register a hook, the hook never runs.
A skill can be present but have a vague `description:`, and then Claude may never select it.
This is not an error: nothing happens, and you see no message.
A path-scoped rule does not load when a shell command changes a file, for example `sed -i`.
A command only exists when you type its name.
To debug "why didn't Dotboost do X", first identify which of these five categories X belongs to.

## Two layers of guardrail

Dotboost protects the target repository at two independent layers:

1. **Permission tiers** (`permissions.deny` / `ask` / `allow` in `settings.json`): path-glob rules and command-prefix rules that Claude Code enforces natively.
   Claude Code applies the deny and ask rules to each subcommand of a compound command, for example `cd src && composer require foo`.
2. **Hooks** (`guard-protected-paths.sh`, `guard-bash.sh`): bash scripts that examine the actual tool call.
   They also catch spellings that a prefix rule does not match, for example the short form `composer req`.

The two layers overlap intentionally.
Most groups of commands that `guard-bash.sh` blocks are also in the `deny` tier.
The hook also blocks some commands that no deny rule covers, for example `mkfs` and `chmod -R 777`.
A hook that exits with code 2 stops the call before Claude Code checks the permission rules.
Thus, a command that the hook blocks never shows an `ask` prompt first.
For the details, see [Guardrails vs. Permissions](hooks/guardrails-vs-permissions.md).

## Rules that always load

Four behaviors must apply when nobody asks for them:

- the dependency policy in `dotkernel-package-status`
- the ASD-STE100 writing style in `dotkernel-writing-style`
- the feature-docs check
- the QA gate: `composer check` before a change is done

The `description:` frontmatter of a skill decides whether the skill *can* load.
It does not decide whether Claude uses the skill when nobody asks for it.
For this reason, each behavior has a rule file in `.claude/rules/dotboost/`.
Claude Code loads these files at the start of each session, with the same priority as `.claude/CLAUDE.md`.
Thus, the project does not need a block in its own `CLAUDE.md`.
For more information, see [Rules](rules.md).

## What's next

- [Permissions](permissions/introduction.md) for the guardrail tiers.
- [Hooks](hooks/introduction.md) for the six lifecycle scripts.
- [Rules](rules.md) for the always-on and path-scoped rules.
- [Skills](skills/introduction.md) for how the eighteen skills are organized.
