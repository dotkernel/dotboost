# Dependency policy

Use this order of preference, and stop at the first match: **already in composer.lock** -> **`dotkernel/*`** -> **`laminas/*` / `mezzio/*`** -> vetted `symfony|doctrine|psr|league` package -> hand-rolled code.

- Never name a package from memory.
  Verify it against `composer.lock`, or against the `dotkernel/*` listing published at <https://www.dotkernel.com/dotkernel-packages.json>.
  Say that any other name is unverified.
- Never run `composer require` in an upstream Dotkernel repository.
  Present a proposal.
  The user decides.
- Before you suggest a package, use the `dotkernel-package-status` skill.
  This also applies to implicit suggestions: "how do I send mail from here?" is a package question.
