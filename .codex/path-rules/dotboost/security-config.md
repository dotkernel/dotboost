---
paths:
  - "config/pipeline.php"
  - "config/autoload/*.global.php"
---

# Security-relevant config

Before you change a file here, load the `dotkernel-security` skill.
Never put a secret in a `*.global.php` file.
Secrets go only in `*.local.php`.
