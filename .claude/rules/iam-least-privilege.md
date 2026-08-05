---
description: Cloud-agnostic least-privilege principles for granting IAM in Terraform
paths:
  - "terraform/**/*.tf"
---

# IAM Least Privilege

These principles hold on every cloud. The provider-specific rule alongside this
one names the resources and the traps that belong to the cloud in use.

## Grant at the narrowest scope available

A grant made at the account, project, or subscription level reaches every
resource under it. When the provider offers a resource-level grant, use it.

Before concluding that a narrower scope is unavailable, check. Ask
`terraform-mcp-server` whether a resource-level IAM resource exists, and read the
role or action reference to see the lowest level it can be granted at. "I could
not find one" is not the same as "there is none".

When you do fall back to a wide scope, record in a comment which constraint
forced it. A wide grant with a reason is reviewable; one without is indistinguishable
from an oversight.

## Impersonation and trust are escalation, not style

A grant that lets one identity become another is the highest-value target in any
IAM configuration. Scope it to the single identity that must be assumed, never to
the container that holds them all.

Treat a finding here as a vulnerability, not a convention violation.

## Never use an authoritative binding

Providers offer both additive and authoritative forms of IAM binding. The
authoritative form silently removes grants that Terraform does not manage,
including ones the platform created for itself. Use the additive form.

## Pick the narrowest predefined role, or write one

Never grant an administrator, owner, editor, or full-access role. Work backward
from the operations the workload actually performs. A blanket read-only role is
not a safe default either, because reading includes secrets.

## Add a condition when the role is still too broad

Every major cloud supports conditional grants. When the role is wider than the
job but no narrower role exists, constrain it by resource path, tag, or
principal attribute.

## One identity per workload

Never reuse a default or shared identity. Separate identities by role, so a
compromised workload reaches only what that workload needs.

## Questions to answer before adding or changing a grant

1. Which resources does this identity reach, and what can it do to them?
2. Can the scope narrow by one step: account to resource, role to a narrower
   role, or by adding a condition?
3. If it stays wide, is the reason recorded in a comment?
