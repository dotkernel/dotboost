---
name: dk-check
description: Run the full QA gate and fix the problems that it reports. Only the user starts this skill, with $dk-check.
---

# Run the QA gate

Load `dotkernel-qa-gate`.
If the user wrote text after `$dk-check`, obey it as an addition to these steps.
Before you run the scripts, make sure that their names in `composer.json` are correct.

1. `composer cs-fix`
2. `composer cs-check`
3. `composer static-analysis`
4. `composer test`

Fix each failure correctly.
Do not add `phpcs.xml` exclusions or `// phpcs:ignore`.
Do not add `@phpstan-ignore-*`.
Do not decrease the level.
Do not skip tests, and do not delete assertions.
If you think that a rule really does not apply, stop and explain why.

At the end, run `composer check` again and paste the real output.
If a check still fails, say so clearly.
Do not hide the failure in a summary.
