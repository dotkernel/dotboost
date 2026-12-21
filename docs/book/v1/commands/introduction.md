# Introduction

A command is a `.md` file under `.claude/commands/` with YAML frontmatter.
The frontmatter has a `description`, `disable-model-invocation: true`, an optional `argument-hint`, and `allowed-tools`.
`allowed-tools` lists the tools that the command can use without a permission prompt.
It does not stop the command from the use of other tools.
Other tools follow the normal permission rules.

A command is different from a skill: it never loads automatically.
`disable-model-invocation: true` stops Claude from starting a command on its own.
It also keeps the description of the command out of the context of each session.
You start a command explicitly when you type its name, for example `/dk-review`.

Dotboost has eight commands.
They cover the lifecycle of a change, from a new route to a diff that is ready for a PR.
See [Reference](reference.md) for the full list, in groups for each stage of the workflow.

## Commands vs. skills

Use a command when you want a specific procedure that you can run again on request.
Examples are to add a route, to run the QA gate, or to write a feature doc.
Use a skill when you want Claude to *know* something automatically while it works on other tasks.
Examples are a naming convention, a validation pattern, or a security rule.
Some commands use skills internally.
For example, `/dk-route` uses `dotkernel-handler-naming` and `dotkernel-module-structure`, and does not copy their guidance.
When the repo is an API project, `/dk-route` and `/dk-review` also load `dotkernel-api-endpoint`.
Thus Claude builds and reviews a new endpoint against the same checklist.

## `/dk-review` runs in a subagent

`/dk-review` has `context: fork` and `agent: dotkernel-reviewer` in its frontmatter.
Thus, the review runs in the `dotkernel-reviewer` subagent, and the text of the command is its task.
The subagent loads up to thirteen skills in its own context, and your session stays small.
The command text also tells Claude to start the subagent, if the review starts in the main session.
