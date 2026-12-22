# OpenAI Codex

Dotboost also configures [OpenAI Codex](https://learn.chatgpt.com/docs) for a Dotkernel project.
Codex gets its own version of the skills, commands, rules, hooks and review agent.
A project can have the two configurations at the same time.

This page agrees with the Codex docs and with the Codex source at version 0.179.0.
Codex changes quickly, so read the linked docs when something has no effect.

## Install

Copy `.codex/` and `.agents/` into the project root:

```bash
cd <project>
git clone --depth 1 https://github.com/dotkernel/dotboost.git .dotboost
mkdir -p .codex .agents
cp -r .dotboost/.codex/. .codex/
cp -r .dotboost/.agents/. .agents/
rm -rf .dotboost
```

The copy overwrites the files that have the same name.
If the project already has its own `.codex/config.toml` or `.codex/hooks.json`, merge these files manually.

Then add the instructions to the `AGENTS.md` file in the project root:

```bash
printf '\n' >> AGENTS.md
cat .codex/AGENTS.md >> AGENTS.md
```

Codex reads the `AGENTS.md` file in the root.
It does not read `.codex/AGENTS.md`, which is only the source of the block.

Then do these steps:

1. Start Codex in the project root, and trust the project.
   Codex ignores `.codex/` in a project that you do not trust.
2. Run `/hooks`, examine the eight Dotboost hooks, and trust them.
   Codex skips each hook until you trust it.
3. Commit `.codex/`, `.agents/` and `AGENTS.md`.

## Update

1. Delete `.codex/path-rules/dotboost/`.
   Thus, a rule that the new version removes does not stay in the project.
2. Copy `.codex/` and `.agents/` again.
3. Replace the Dotboost block in `AGENTS.md`:

```bash
sed -i.bak '/<!-- dotboost:begin/,/<!-- dotboost:end/d' AGENTS.md
cat .codex/AGENTS.md >> AGENTS.md
rm AGENTS.md.bak
```

The `sed` command removes only the text between the `dotboost:begin` and `dotboost:end` markers.
Your other text stays.
If the update changes `hooks.json`, trust the hooks again.

## Where each part is

| Claude Code | Codex |
| --- | --- |
| `.claude/rules/dotboost/*.md` | A block in `AGENTS.md`, from `.codex/AGENTS.md` |
| `.claude/rules/dotboost/paths/` | `.codex/path-rules/dotboost/`, which a hook reads |
| `.claude/skills/` | `.agents/skills/dotkernel-*/` |
| `.claude/commands/` | `.agents/skills/dk-*/` |
| `.claude/agents/dotkernel-reviewer.md` | `.codex/agents/dotkernel-reviewer.toml` |
| `.claude/hooks/` | `.codex/hooks/`, registered in `.codex/hooks.json` |
| `.claude/markdownlint.jsonc` | `.codex/markdownlint.jsonc` |
| Permission tiers in `.claude/settings.json` | `.codex/rules/dotboost.rules` |
| `env` in `.claude/settings.json`, and `.claude/statusline.sh` | `.codex/config.toml` |

## Skills and commands

Type `$` to select a skill, or run `/skills`.
For example, `$dk-route POST /book/{id}/review` does the same procedure as `/dk-route` in Claude Code.
Each `dk-*` skill has `allow_implicit_invocation: false`, so only you can start it.

From version 0.176.0, Codex CLI shows the model only the name and the location of a skill, not its description.
For this reason, the `AGENTS.md` block has a table that tells Codex which skill to read for each task.
If you want Codex to see the descriptions too, add this to `~/.codex/config.toml`:

```toml
[features]
omit_skill_descriptions = false
```

## Hooks

Codex edits files with `apply_patch`, and one patch can change many files.
Thus, each file hook reads the file names from the patch, and examines all of them.

| Event | Hook | What it does |
| --- | --- | --- |
| `SessionStart` | `session-start.sh` | Prints the briefing about the project |
| `PreToolUse` on a shell command | `guard-bash.sh` | Blocks installs, migrations, publishing git commands and destructive commands |
| `PreToolUse` on a shell command | `guard-secret-reads.sh` | Blocks `cat`, `sed` and similar commands on a secret file |
| `PreToolUse` on a patch | `guard-protected-paths.sh` | Blocks a patch that changes a protected file |
| `PreToolUse` on a patch | `path-rules.sh` | Sends the path rules that match the files |
| `PostToolUse` on a patch | `normalize-file.sh` | Corrects the encoding, the line endings and the whitespace |
| `PostToolUse` on a patch | `php-lint.sh` | Reports PHP syntax errors |
| `PostToolUse` on a patch | `markdown-lint.sh` | Reports Markdown violations, if `markdownlint-cli2` is installed |

`lib.sh` is not a hook.
It holds the functions that read the command and the file names from the payload.

Codex starts all the hooks of one event at the same time.
Thus, the two lint hooks can read a file while `normalize-file.sh` writes it.
For this reason, they examine a file again after one second before they report a problem.

## Differences from Claude Code

- **The allow tier is smaller.**
  In Codex, an `allow` rule runs the command outside the sandbox.
  Only the commands that the sandbox breaks have such a rule: `composer check`, `composer static-analysis`, `php ./vendor/bin/phpstan` and `git checkout --`.
  The other QA commands run in the sandbox without a prompt.
- **There is no ask tier for files.**
  A Codex hook can block an edit, but it cannot ask for approval.
  For `config/pipeline.php`, the authorization config, `phpcs.xml` and similar files, the `AGENTS.md` block tells Codex to ask first.
  Nothing enforces this instruction.
- **The guard for secrets is a hook.**
  A Codex permission profile can deny the read of a file, but that rule also applies to the commands that you approve.
  Then `composer test` could not read `config/autoload/local.test.php`.
  The hook blocks `cat`, `head`, `tail`, `sed` and similar commands on these files.
  A `grep -r` or a PHP script can still read them.
- **A path rule arrives with the edit.**
  Claude Code loads a path-scoped rule when Claude reads a matching file.
  Codex gets the rule when it sends the patch.
- **A shell command can change a file without the file hooks.**
  The `AGENTS.md` block tells Codex to use `apply_patch`.
- **The network is off in the default sandbox.**
  Codex asks for approval before it fetches the dotkernel.com package listing with a shell command.
- **The status line has only built-in items.**
  `config.toml` selects the directory, the branch, the model, the context and the two usage limits.

The approval policy, the sandbox mode and the model are personal settings.
Set them in `~/.codex/config.toml`.

## Windows

Codex runs a hook on native Windows through `cmd.exe`.
Each hook has a `commandWindows` value that needs `bash` on the `PATH` and a session that starts in the project root.
Nobody tested these commands on native Windows yet.
If the hooks do not run, use WSL.

## Verify

1. Start Codex, and ask *"which Dotkernel variant is this?"*.
   Codex must know the answer from the briefing of the session-start hook.
2. Ask *"where does a new Doctrine entity go?"*.
   Codex must read `dotkernel-module-structure`.
3. Ask Codex to edit `vendor/autoload.php`.
   The hook must block the patch.
4. Ask Codex to run `cd src && composer req foo`.
   The hook must block the command.
5. Test the command rules without a session:

```bash
codex execpolicy check --pretty --rules .codex/rules/dotboost.rules -- composer require foo/bar
```

The decision must be `forbidden`.

If a part has no effect, read the Codex docs for [hooks](https://learn.chatgpt.com/docs/hooks), [rules](https://learn.chatgpt.com/docs/agent-configuration/rules), [skills](https://learn.chatgpt.com/docs/build-skills), [subagents](https://learn.chatgpt.com/docs/agent-configuration/subagents) or [`AGENTS.md`](https://learn.chatgpt.com/docs/agent-configuration/agents-md).

## Maintain the two configurations

The two configurations are separate, and no script keeps them the same.
When you change a part of one configuration, make the same change in the other one.
The table in [Where each part is](#where-each-part-is) gives the two locations.

- **Skills:** the two copies are identical, except for five lines that are specific to one tool.
  When you add a skill, also add a row to the table in `.codex/AGENTS.md`.
- **Hooks:** `guard-bash.sh` and `session-start.sh` are almost identical in the two configurations.
  The file hooks have a different structure, because one patch can hold many files.
- **Bash rules:** the `deny` and `ask` tiers of `.claude/settings.json` agree with `.codex/rules/dotboost.rules`.
- **File rules:** the `Edit` rules in the `ask` tier and the `Read` rules in the `deny` tier agree with the "Files" section of `.codex/AGENTS.md`.
  For a `Read` rule, also update `.codex/hooks/guard-secret-reads.sh`.

To find a skill that you changed in only one configuration, run this command from the Dotboost root:

```bash
diff -r .claude/skills .agents/skills
```
