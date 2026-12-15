---
description: Check formatting, validate, and lint every Terraform layer. Use before committing Terraform changes, or when asked to verify Terraform locally.
allowed-tools: Bash(mise run verify*), Bash(mise run format*), Bash(git diff *), Bash(git status)
---

# Terraform Verify

```bash
mise run verify
```

The task walks every directory under `terraform/`, so it needs no layer list and
stays correct when layers are added. Before `mise run setup` has created
`terraform/`, it walks `cloud-profiles/*/terraform/` instead.

Never run a command that reaches the cloud. `mise run init` and `mise run setup`
are denied for you; the user runs those.

## What it checks

Per layer: `terraform fmt -check`, then `terraform validate` when the layer has a
`.terraform/` directory, then `tflint`. Then `yamllint` over the repository.

## When it reports a formatting diff

```bash
mise run format
```

Then run `verify` again.

## When it skips validate

The message names the cause: the layer has no provider installed. Tell the user
to run this, and do not run it yourself.

```bash
mise run init
```

## When tflint reports a missing plugin

Tell the user to run `tflint --init`, and stop. Do not install plugins.

## Reporting

Show failing output verbatim; never replace it with a summary. State which layers
were skipped and why. A skipped validate is not a pass.
