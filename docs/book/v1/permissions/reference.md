# Reference

## Never read

`Read` denies.
Claude's file tools and the Bash file commands that Claude Code recognises (`cat`, `head`, `tail`, `sed`, `tee`) cannot open these files.
The rules do not cover a command that reads files without their names, such as `grep -r`:

- `.env`
- every `*.local.php`
- `config/autoload/local.php`
- `config/autoload/local.test.php`
- `data/oauth/`

## Never written

`Edit` denies.
Claude Code applies `Edit` rules to each file-editing tool, and also to `Write`.
`guard-protected-paths.sh` also blocks these paths for each file-writing tool at the hook layer (for `data/`, only `cache/`, `lock/` and `oauth/`):

- dependency manifests: `composer.json`, `composer.lock`, `package.json`, `package-lock.json`
- `vendor/`, `node_modules/`
- `data/`, `log/`, `public/uploads/`
- all files under `Migration/` or `Migrations/`
- every `*.local.php`, `config/autoload/local.php`, `config/autoload/local.test.php`

## Never run

`Bash` denies:

- `composer require`/`remove`/`update`/`install`/`global`, and `composer development-enable`/`development-disable`
- the `npm`/`yarn`/`pnpm` install and removal verbs, and `pip install`
- `git push`, `git reset --hard`, `git clean`, `git submodule`, `git rebase`, `git filter-branch`
- `rm -rf`
- `doctrine-migrations migrate`/`execute`, also by the full names `migrations:migrate`/`migrations:execute`
- `fixtures:execute`, `orm:schema-tool:drop` and `orm:schema-tool:update` through `bin/doctrine`

The rules use the space form, for example `Bash(git push *)`.
The [Claude Code permissions docs](https://code.claude.com/docs/en/permissions) say that the older form `Bash(git push:*)` matches the same commands.

## Ask first

- the other `doctrine-migrations` and `bin/doctrine` commands, `bin/cli.php`
- `mysql`/`mariadb`
- `git commit`/`add`/`merge`
- `config/pipeline.php`, `config/config.php`, the authorization config
- `phpcs.xml`/`phpstan.neon`/`phpunit.xml`
- `.github/`, `CHANGELOG.md`, `SECURITY.md`, the project README

## Allowed outright

- the Composer QA scripts: `check`, `cs-check`, `cs-fix`, `static-analysis`, `test`
- `clear-config-cache`, `development-status`, `dump-autoload`
- `php ./vendor/bin/phpcs`, `phpcbf`, `phpstan`, `phpunit` — only with the `php ./` prefix.
  A bare `vendor/bin/phpunit` shows a prompt
- `markdownlint-cli2`, `./node_modules/.bin/markdownlint-cli2`
- `php -l`, `php -v`, `php -m`
- `date +%F`
- read-only git: `status`, `diff`, `log`, `show`, `branch`, `ls-files`, `config --get`
- `git checkout -- <path>`.
  This command discards the changes in `<path>` that are not committed.
  No rule matches the other `git checkout` commands, so the active permission mode decides if Claude Code shows a prompt
- edits under `docs/features/` and `documentation/features/`
