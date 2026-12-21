# QA gate

Before you say that a change is done, run `composer check`.
In a project that renders Twig templates, also run `composer twig-cs-check`.
Give the command and its result in your answer.
If a check fails, load the `dotkernel-qa-gate` skill and fix the cause.
Do not add a phpcs exclusion or a `@phpstan-ignore` to make a check pass.
Do not skip a test.
