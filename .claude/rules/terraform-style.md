---
description: Terraform coding conventions for this repository
paths:
  - "terraform/**/*.tf"
  - "terraform/**/*.tftpl"
---

# Terraform Style

Based on HashiCorp's
[Terraform style guide](https://developer.hashicorp.com/terraform/language/style)
and Google's
[Best practices for using Terraform](https://docs.cloud.google.com/docs/terraform/best-practices-for-terraform),
narrowed to what applies to a repository that has root modules only. The Google
guide is provider-specific in places; the conventions kept here are not.

## Naming

- Delimit words with underscores, not hyphens
- Keep resource names singular
- Do not repeat the resource type in the name: `<provider>_storage_bucket.data`,
  not `<provider>_storage_bucket.data_bucket`

## Variables

- Every variable has a `description` and an explicit `type`
- Put the unit in the name of a numeric variable: `job_timeout_seconds`, not
  `job_timeout`
- Give a `default` only to environment-independent values. Environment-specific
  values such as `project_id` get no default, so a missing value fails loudly
- Add `validation` when the accepted values are a fixed set

## Outputs

- Every output has a `description`
- Reference resource attributes rather than passing an input variable straight
  through, so the dependency graph stays intact

## File layout

- Group resources by kind, one file per kind: `iam.tf`, `storage.tf`, `compute.tf`
- Declare variables in `variables.tf` and outputs in `outputs.tf`
- Put a data source next to the resource that references it. Move data sources
  into `data.tf` only once there are many
- Give templates the `.tftpl` extension and keep them in `templates/`

## Resource behavior

- Add `lifecycle { prevent_destroy = true }` to resources that hold state and
  cannot be rebuilt
- Put attributes that something outside Terraform rewrites into
  `lifecycle { ignore_changes = [...] }`. A container image that a deploy
  pipeline replaces is the usual case
- Write `depends_on` only for a dependency Terraform cannot infer. Enabling an
  API is the usual case
- Use `count` to create a resource conditionally and `for_each` to create copies

## Expressions

- Keep interpolations short. Split a complicated expression into `locals`, even
  when the result is read once. This is the exception `coding-standards.md` makes
  to its rule against single-use names
- Never put more than one ternary on a line

## Versions

- Pin provider versions in `.terraform.lock.hcl`
- Every file conforms to `terraform fmt`

## Conventions this repository does not adopt

- **Naming a lone resource `main`.** That convention assumes a module holding one
  resource of a kind. Files here hold several resources serving different
  purposes, so `main` would not distinguish them.
- **The `examples/`, `helpers/`, `scripts/`, and `files/` directories.** Those
  belong to reusable modules published for others to consume. This repository has
  root modules only.
