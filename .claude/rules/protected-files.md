---
description: Files that must not be edited directly
---

# Protected Files

Do not edit these. Describe the change that is needed and let the user make it.

- `terraform/*/.terraform.lock.hcl` — written by `terraform providers lock`

`.claude/settings.json` denies `Edit` and `Write` on it. This file records why;
that one enforces it.

A file holding identifiers of pre-existing cloud resources, such as an
`import.tf`, belongs on this list too. Add it here and to the deny rules together
when the project gains one.
