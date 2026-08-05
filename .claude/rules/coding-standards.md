---
description: Coding conventions that apply regardless of file type
---

# Coding Standards

## Comments explain why, never what

Never write a comment that restates what the code does. Code carries that
through naming and structure. A comment is warranted only for a reason a reader
cannot recover from the code: a constraint, a workaround, a rejected
alternative. When you want to explain what code does, rewrite the code instead.

```hcl
# Forbidden: restates the declaration below it
# コンテナイメージ用のレジストリを作る
resource "..." "app" {

# Allowed: a reason that is not visible anywhere in the code
# 初回 apply の時点ではレジストリにイメージが無いため placeholder で作成する。
image = var.placeholder_image
```

Write comments in Japanese.

## Do not keep code for backward compatibility

Delete a variable or resource as soon as it stops being used. Nothing is kept in
case something still references it. Find out, then remove it.

An `import` block is the exception when the file that holds it says so. Record
the reason there, not here.

## Do not paper over a missing value

Never use `try()` or `coalesce()` to substitute a value that should have been
supplied. Constrain the input with a variable `validation` so the failure happens
at plan time with a message that names the problem.

## Do not introduce single-use names

A `locals` entry read once belongs at the place that reads it. The exception is
the one `terraform-style.md` names: an expression too tangled to read inline
earns a `locals` entry even when it is read once.

## Boolean names are affirmative and prefixed

Start boolean variables with `is_`, `has_`, or `should_`, and never name the
negative case: `is_cleanup_dry_run`, not `cleanup_dry_run` and not
`is_not_cleanup`. Google's Terraform guidance asks only for affirmative names;
this rule is narrower and satisfies it.

## Do not abbreviate

Spell names out. This governs every name you choose: variables, resources, files,
directories, `mise` tasks, branches. Write `application-infrastructure`, not
`app-infra`; `format`, not `fmt`. Only abbreviations a reader passes without
pausing are allowed: `ID`, `URL`, `IAM`, `VPC`, `CPU`.

Names you did not choose stay as their owner spells them. `aws_s3_bucket` is the
provider's, and `terraform fmt` is Terraform's subcommand. The rule reaches the
task you wrap it in, not the command inside.

## Separate steps with blank lines

Group the statements that accomplish one step, and leave a blank line between
groups.

## Write a value once

Never repeat a literal in two places. Derive the second from the first:

```hcl
connector_timeout_seconds = var.job_timeout_seconds + 300
```

This crosses file types. A value that lives in `variables.tf` is referenced from
the README, never copied into it.
