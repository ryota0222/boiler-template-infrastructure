---
description: Files that must not be edited directly, or only after asking the user
---

# Protected Files

## Never edit

Do not edit these. Describe the change that is needed and let the user make it.

- `terraform/*/.terraform.lock.hcl` — written by `terraform providers lock`

`.claude/settings.json` denies `Edit` on it, which covers the `Write` tool too.
This file records why; that one enforces it.

A file holding identifiers of pre-existing cloud resources, such as an
`import.tf`, belongs on this list too. Add it here and to the deny rules together
when the project gains one.

## Ask first

These files enforce the lint and review gates. Editing them to make a finding go
away removes the protection the gate exists to provide. `.claude/settings.json`
asks the user before Claude's file tools edit them (`permissions.ask`). That rule
does not cover a script run through Bash, so do not edit them that way either.
Describe the change and the reason, and ask.

- `.claude/settings.json` — do not widen a permission or remove a deny rule to
  get a blocked command through
- `.github/workflows/**` — do not remove a check or skip it
- `.tflint.hcl` and `.yamllint.yaml` — fix the code instead of loosening a rule
- `REVIEW.md` — it tells `/code-review` what not to report; do not add an
  exclusion or lower the Nit cap to make a finding go away
