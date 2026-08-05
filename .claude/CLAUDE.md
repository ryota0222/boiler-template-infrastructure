# infrastructure

Terraform-managed cloud infrastructure.

## Layers

Each directory under `terraform/` is a layer with its own state and its own place
in the apply order. `.claude/rules/terraform-layers.md` holds the current list,
what each owns, and how to add one.

Before adding a resource, decide which layer owns it. Never put a resource in an
existing layer merely because that layer already exists.

## Never do

- Every command that reaches the cloud is denied in `.claude/settings.json`:
  Terraform `apply`, `plan`, `destroy`, `init`, `import`, `state`, `refresh`,
  `force-unlock`, `taint`, and `untaint`, plus the cloud CLIs. Present the command
  and let the user run it. In a runbook, put `apply` and the follow-up
  verification `plan` in separate code blocks so the two cannot be pasted and run
  as one.
- Never commit anything under `docs/`. Design documents and implementation plans
  stay untracked.
- Never implement behavior that could not be confirmed against a primary source.
  Say it is unverified instead.

## Tools

Invoke pinned tools as `mise exec -- <command>`. A bare `terraform` resolves to a
different version than `.mise.toml` pins.

Run `/terraform-verify` to check Terraform changes locally.

## Primary sources

- Terraform provider versions and resource schemas: the `terraform-mcp-server`
  MCP server. Call `get_latest_provider_version` and `get_provider_details`
  before writing a resource.
- Library and CLI documentation: the `context7` MCP server.
- Cloud service behavior, quotas, and regional availability: the provider's own
  documentation site. Read it rather than inferring from the Terraform schema;
  the schema describes what the API accepts, not what the service supports.

## Language

Files under `.claude/` are written in English. Code comments, the README, commit
messages, and pull request descriptions are written in Japanese.
