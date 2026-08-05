---
description: Which Terraform layer owns a resource, and how to add a layer
paths:
  - "terraform/**"
---

# Terraform Layers

Each directory under `terraform/` is a layer: its own root module, its own state,
its own place in the apply order. A layer exists to separate things that change
on different schedules.

## The layers this project has

| Layer | Owns | Applies after |
| --- | --- | --- |
| `bootstrap` | The state backend, and the identity Terraform runs as | nothing |
| `application-infrastructure` | The application workload | `bootstrap` |

Keep this table current. It is the answer to "where does this go", so a stale row
sends the next resource to the wrong place.

## Layers this project does not have

Reference architectures for a full landing zone — Google Cloud's
[terraform-example-foundation](https://github.com/terraform-google-modules/terraform-example-foundation),
AWS's Landing Zone guidance — separate more than these two. Common additional
layers, in the order they usually apply:

| Layer | Owns |
| --- | --- |
| `organization` | Org-wide policy, folders or organizational units, audit log destinations, shared key management and secrets |
| `environments` | Per-environment isolation: one directory or one workspace per environment, holding what that environment shares |
| `networks` | The network fabric: VPCs, subnets, firewall or security group baselines, DNS, egress |
| `projects` | The accounts or projects that workloads land in, and their attachment to the network |

A project starts without these because it deploys into an account someone else
created, on a network it does not own, for a single environment. Each of those
is a fact about today, not a rule. When one stops being true, the layer it
implied is the thing to add.

Splitting environments is the most common growth. It can be another directory
level (`terraform/environments/production/`) or Terraform workspaces. Pick one
and record which in the table above; mixing the two makes the state layout
unguessable.

## Placing a new resource

1. Is it a prerequisite for running Terraform at all — state storage, or the
   identity Terraform runs as? Put it in `bootstrap`.
2. Is it part of the application workload? Put it in
   `application-infrastructure`.
3. Does it belong to a layer this project does not have? Stop and ask the user
   whether to introduce that layer. Do not place it in
   `application-infrastructure` because that layer happens to exist.

A resource that changes only when the platform changes does not belong beside
resources that change when the application changes.

## Naming a layer

Spell directory names out. Reference architectures abbreviate their stage names;
this repository does not.

## Adding a layer

A new layer is a directory under `terraform/` with its own `backend.tf`, a state
key or prefix matching the directory name, and a documented position in the apply
order.

The `mise` tasks walk `terraform/*/`, so `verify`, `format`, and `init` pick up a
new layer with no change. Two places still name layers and must be updated by hand:

- the table at the top of this file
- the matrix in `.github/workflows/run-ci.yaml`

A layer missing from the CI matrix passes review without ever being validated, so
add it in the same commit that creates the directory.

The state bucket name is written literally in every `backend.tf`, because a
backend block cannot resolve variables. Do not try to replace it with one. Every
other environment-dependent value arrives through the environment, declared in
`.mise.local.toml`, which is gitignored. Use `TF_VAR_*` for a Terraform variable.
When the backend needs the same value the provider does, drop the variable and
use the provider's own environment variable, so the two cannot drift apart.
