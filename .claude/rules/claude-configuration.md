---
description: Conventions for files under .claude/
paths:
  - ".claude/rules/**"
  - ".claude/skills/**"
---

# Claude Configuration Conventions

Write every file under `.claude/rules/` and `.claude/skills/` in English,
including the frontmatter `description`. These files get copied between
repositories, and one language keeps them mergeable.

Everything the project ships stays in Japanese: code comments, the README, commit
messages, and pull request descriptions.

Keep one topic per rule file. A rule that matters only for certain files carries a
`paths` list so it loads only for those files. A rule with no `paths` loads in
every session, so it earns its place only if it applies everywhere.

Name rule and skill files in full words. This file is `claude-configuration.md`,
not `claude-config.md`.

A rule states what to do. `.claude/settings.json` decides what is possible.
Anything that must hold regardless of the agent's judgment belongs in the deny
list, not only in prose.

Deny rules match the command string, so a wrapper hides what it runs. A `mise`
task is such a wrapper: `mise run verify` does not contain the word `terraform`.
Every task is therefore listed in `settings.json` by name, allowed or denied.
Adding a task without adding it there leaves it merely prompting.

Two holes remain open by design, because closing them would break the work:
`.mise.toml` is editable, so a task body can be rewritten; and `python3` can call
a cloud SDK directly. String matching cannot cover either. They are the limit of
this mechanism, not an oversight in it.

State the rule. Do not explain what the rule does.
