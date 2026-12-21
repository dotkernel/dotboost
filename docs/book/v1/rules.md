# Rules

A rule is a Markdown file under `.claude/rules/`.
Dotboost puts its rules in `.claude/rules/dotboost/`, so they stay apart from the rules of the project.
Claude Code finds the files in subdirectories too.

The `description:` of a skill decides only whether the skill *can* load.
A rule is different: Claude Code loads it without a match on a description.
Dotboost uses rules for the behaviors that must apply when nobody asks for them, and to load the correct skill for a file.

## Rules that always load

A rule without `paths:` frontmatter loads at the start of each session, with the same priority as `.claude/CLAUDE.md`.

| File | What it makes Claude do |
| --- | --- |
| `dependency-policy.md` | Follow the dependency ladder, and load `dotkernel-package-status` before it suggests a package |
| `writing-style.md` | Write all prose in ASD-STE100 Simplified Technical English, and load `dotkernel-writing-style` first |
| `feature-docs.md` | Read the feature doc of an area before a change, and update that doc after the change |
| `qa-gate.md` | Run `composer check` before it says that a change is done, and show the result |

Each of these files is short, because each line uses context in each session.

## Path-scoped rules

The files in `.claude/rules/dotboost/paths/` have a `paths:` list in their frontmatter.
The globs start at the project root.
Claude Code loads the rule when Claude reads, writes or edits a file that matches.
A `cat` or `head` on the file also loads the rule.
A shell command that changes the file, such as `sed -i`, does not load it.

| File | Paths | Skill to load |
| --- | --- | --- |
| `core-layer.md` | `src/Core/**` | `dotkernel-module-structure` |
| `persistence.md` | `Entity/`, `Repository/`, `Enum/`, `DBAL/` and `Migration/` under `src/`, and `data/doctrine/migrations/` | `dotkernel-doctrine-entities` |
| `handlers-and-routes.md` | `Handler/`, `Controller/`, `RoutesDelegator.php`, and the authorization config | `dotkernel-handler-naming`, and `dotkernel-api-endpoint` in an API project |
| `module-wiring.md` | `ConfigProvider.php`, `config/config.php` | `dotkernel-module-structure` |
| `input-validation.md` | `InputFilter/`, `Form/` | `dotkernel-input-validation` |
| `responses.md` | `Collection/`, `src/*/templates/` | `dotkernel-responses` |
| `openapi.md` | `OpenAPI.php` | `dotkernel-openapi` |
| `security-config.md` | `config/pipeline.php`, `config/autoload/*.global.php` | `dotkernel-security` |
| `tests.md` | `test/**` | `dotkernel-testing` |

A path-scoped rule only tells Claude which skill to load, and gives one or two facts that prevent a silent failure.
The skill holds the full guidance.

## Change the rules

To turn off one rule in a project, delete its file.
To add a rule for a skill, add a file to `paths/` with the globs of the files that the skill covers.
The `paths` key is the only frontmatter key that Claude Code reads from a rule.
To see the instruction files that loaded in a session, run `/context all`.
See the [memory docs](https://code.claude.com/docs/en/memory) for the full behavior.
