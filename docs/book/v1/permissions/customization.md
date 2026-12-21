# Customization

The `ask` and `allow` tiers in [Reference](reference.md) are default values, not fixed policy.
`.claude/settings.local.json` is a layer on top of `settings.json`, and git ignores it.
Claude Code combines the rules from both files.
It checks `deny` first, then `ask`, then `allow`.
Thus the local file can add rules, but it cannot relax a shared rule:

- A local `allow` removes the prompt only for a command that no shared `ask` or `deny` rule matches.
- A local `ask` or `deny` makes a command stricter for you.

To change a shared `ask` rule, edit `settings.json` for the whole team, and commit the change.
Do not edit the shared file only for your own preference.

```bash
cp .claude/settings.local.json.example .claude/settings.local.json
```

The `deny` tier (never read, never written, never run) protects secrets and prevents destructive operations, for each person who runs the session.
A local file cannot relax it.

## Session preferences

The shared `settings.json` sets no permission mode, theme, UI or spinner verbs.
`settings.local.json.example` has a sample of each.
The samples are `permissions.defaultMode: "auto"`, `theme: "dark"`, `tui: "fullscreen"` and a `spinnerVerbs` list with a Dotkernel theme.
Keep the samples that you want and delete the others.
The `defaultMode: "auto"` entry only shows the key.
It does not work from that file.
Claude Code does not apply `auto` from project or local settings.
The session starts without auto mode, and you get no error.
To use auto mode, set `permissions.defaultMode` in `~/.claude/settings.json`.
See [Permission modes](https://code.claude.com/docs/en/permission-modes).

## Status line placement

`settings.local.json.example` also has a different `statusLine.command`.
It points to `~/.claude/statusline.sh`, not to the copy in the project.
Use it if you want one shared status line for all projects, not one for each repo.
See [Status Line](../status-line.md).
