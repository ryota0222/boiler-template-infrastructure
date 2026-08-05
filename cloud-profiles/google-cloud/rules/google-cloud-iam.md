---
description: Least-privilege rules for granting Google Cloud IAM in Terraform
paths:
  - "terraform/**/*.tf"
---

# Google Cloud IAM Least Privilege

Read `.claude/rules/iam-least-privilege.md` first. This file holds what is
specific to Google Cloud.

## Grant at the narrowest scope available

`google_project_iam_member` applies to *every* resource in the project. When a
resource-level IAM resource exists, use it instead.

| Target | Resource to use |
| --- | --- |
| Service account | `google_service_account_iam_member` |
| Cloud Storage bucket | `google_storage_bucket_iam_member` |
| Cloud Run job | `google_cloud_run_v2_job_iam_member` |
| Cloud Run service | `google_cloud_run_v2_service_iam_member` |
| Artifact Registry repository | `google_artifact_registry_repository_iam_member` |
| Pub/Sub topic | `google_pubsub_topic_iam_member` |

Not every service has one. Workflows and Eventarc triggers have no IAM resource
in the `hashicorp/google` provider, so grants aimed at them can only be made at
project scope. Confirm with `terraform-mcp-server` before concluding that a
narrower scope is unavailable.

Two things must both hold before falling back to `google_project_iam_member`:

1. No resource-level IAM resource exists for the target, and
2. The role's reference page on `docs.cloud.google.com` lists **Project** under
   "Lowest-level resources where you can grant this role".

When you fall back, record in a comment which of the two forced it.

## Impersonation roles are always resource-scoped

Granting `roles/iam.serviceAccountTokenCreator` or `roles/iam.serviceAccountUser`
at project scope lets the member impersonate **any service account in the
project**. That is privilege escalation, not a style issue.

```hcl
# Wrong: can impersonate every service account in the project
resource "google_project_iam_member" "pubsub_token_creator" {
  project = var.project_id
  role    = "roles/iam.serviceAccountTokenCreator"
  member  = "serviceAccount:service-${data.google_project.current.number}@gcp-sa-pubsub.iam.gserviceaccount.com"
}

# Right: limited to the one service account that needs to be impersonated
resource "google_service_account_iam_member" "pubsub_token_creator_trigger" {
  service_account_id = google_service_account.trigger.name
  role               = "roles/iam.serviceAccountTokenCreator"
  member             = "serviceAccount:service-${data.google_project.current.number}@gcp-sa-pubsub.iam.gserviceaccount.com"
}
```

This holds when the member is a Google-managed service agent
(`service-<number>@gcp-sa-*.iam.gserviceaccount.com`). Google operating the
account is not a reason to widen what it can reach.

## Never use `_iam_binding` or `_iam_policy`

Both are authoritative and silently remove grants that Terraform does not manage.
Use `_iam_member`.

## Pick the narrowest predefined role

Never grant `roles/owner`, `roles/editor`, or a `roles/*.admin` role. Work
backward from the operations actually needed: `roles/storage.objectViewer` for
reads, `roles/storage.objectUser` when writes are required.

## Add an IAM condition when the role is still too broad

```hcl
condition {
  title      = "input prefix read-only"
  expression = "resource.name.startsWith(\"projects/_/buckets/${google_storage_bucket.data.name}/objects/input/\")"
}
```

## One service account per workload

Never use the default compute service account. Separate identities by role, so
that a compromised workload reaches only what that workload needs.

## Questions to answer before adding or changing a grant

1. Which resources does this member reach, and what can it do to them?
2. Can the scope narrow by one step: project to resource, role to a narrower
   role, or by adding a condition?
3. If it stays at project scope, is the reason recorded in a comment?
