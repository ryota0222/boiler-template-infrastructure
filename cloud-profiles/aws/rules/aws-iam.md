---
description: Least-privilege rules for granting AWS IAM in Terraform
paths:
  - "terraform/**/*.tf"
---

# AWS IAM Least Privilege

Read `.claude/rules/iam-least-privilege.md` first. This file holds what is
specific to AWS.

## Never use a managed policy that ends in FullAccess

`AdministratorAccess`, `PowerUserAccess`, and any `*FullAccess` managed policy
grant far more than a workload needs. Write a customer-managed policy that names
the actions the workload calls.

`ReadOnlyAccess` is not safe either: it reads every secret, parameter, and
object in the account.

## Scope every statement to a resource ARN

`"Resource": "*"` is the AWS form of a project-wide grant. Name the ARNs.

```hcl
# Wrong: reaches every bucket in the account
data "aws_iam_policy_document" "wrong" {
  statement {
    actions   = ["s3:GetObject"]
    resources = ["*"]
  }
}

# Right: one bucket, one prefix
data "aws_iam_policy_document" "right" {
  statement {
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.data.arn}/input/*"]
  }
}
```

A few actions genuinely do not accept a resource ARN. When you hit one, confirm
it in the service authorization reference on `docs.aws.amazon.com` and record
what you found in a comment.

## Trust policies are the escalation surface

`assume_role_policy` decides who can become the role. The AWS equivalent of
project-wide impersonation is a trust policy whose principal is the whole
account.

```hcl
# Wrong: any principal in the account can assume this role
principals {
  type        = "AWS"
  identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
}

# Right: the one role or service that needs it
principals {
  type        = "Service"
  identifiers = ["ecs-tasks.amazonaws.com"]
}
```

For an external account, always pair the principal with an `sts:ExternalId`
condition. Without it the trust is confused-deputy prone.

For a federated principal, constrain `sub` and `aud`. A GitHub Actions OIDC role
whose condition allows `repo:org/*:*` can be assumed from any repository in the
organization.

## Prefer roles over users

Never create an `aws_iam_user` with long-lived access keys for a workload. Use a
role that the compute service assumes. Access keys do not rotate on their own and
end up in environment files.

## Attach policies, do not inline them into a group of unrelated roles

Use `aws_iam_role_policy` for a policy that belongs to exactly one role, and a
customer-managed `aws_iam_policy` when several roles genuinely share it. Do not
attach one broad shared policy to every role because it was convenient.

## Add a condition when the action list is still too broad

```hcl
condition {
  test     = "StringEquals"
  variable = "aws:PrincipalTag/team"
  values   = ["platform"]
}
```

## Permissions boundaries and SCPs are not a substitute

A boundary caps what a role can do; it does not make an over-broad policy
acceptable. Write the narrow policy anyway.
