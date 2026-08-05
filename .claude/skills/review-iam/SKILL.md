---
description: Audit IAM grants for least privilege. Use before opening a pull request that touches IAM, or when asked to review permissions.
argument-hint: "[git-diff-range | --all]"
allowed-tools: Bash(git diff *), Bash(git status), Bash(grep *)
---

# Review IAM

Audit IAM grants against `.claude/rules/iam-least-privilege.md` and the
provider-specific rule beside it. Read both first. They hold the criteria; this
skill holds only the procedure and the output format.

## Collect

With no argument, audit the uncommitted working tree:

```bash
git diff HEAD -- 'terraform/**/*.tf'
```

With `--all`, audit every grant currently in the repository rather than a diff.
Read the matching files directly:

```bash
grep -rln '_iam_member\|_iam_binding\|_iam_policy\|service_account' terraform --include='*.tf'
```

With any other argument, treat it as a git range such as `main...HEAD`:

```bash
git diff <range> -- 'terraform/**/*.tf'
```

Pull out every:

- IAM resource, whatever the provider calls it: a member, binding, policy, policy
  document, role, or role attachment
- attribute that assigns an identity to a workload, such as a service account or
  an instance profile
- trust or assume-role policy

## Judge

Apply the rules to each grant.

When a grant is made at account, project, or subscription scope, first establish
whether a narrower scope is even available. Ask `terraform-mcp-server` whether
the target service has a resource-level IAM resource. When none exists, the wide
scope is forced, and the finding is about the missing explanation rather than the
scope itself.

When a role's or action's reach is unclear, do not guess. Read the provider's own
reference and check the lowest level it can be granted at.

## Report

| Level | Applies when |
| --- | --- |
| Critical | An impersonation or trust grant names a whole account, project, or organization rather than one identity; an administrator, owner, editor, or full-access role is granted; an authoritative binding is used where an additive one exists |
| Warning | The grant could move to a resource, a narrower role exists, a condition could be added, or a forced wide-scope grant carries no comment explaining why |
| OK | Granted at the narrowest available scope, with a comment when scope was forced |

Report every grant with its file and line. Attach corrected HCL to each Critical
and to each Warning that can be narrowed. For a Warning that is only missing an
explanation, attach the comment to add.

State the total count per level. When nothing reaches Critical, say so plainly
rather than leaving it implied.
