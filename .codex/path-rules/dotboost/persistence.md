---
paths:
  - "src/**/Entity/**"
  - "src/**/Repository/**"
  - "src/**/Enum/**"
  - "src/**/DBAL/**"
  - "src/**/Migration/**"
  - "data/doctrine/migrations/**"
---

# Entities, repositories and migrations

Before you add or change a file here, load the `dotkernel-doctrine-entities` skill.
Never edit a migration by hand.
Change the entity, and then generate the migration with `doctrine-migrations diff`.
