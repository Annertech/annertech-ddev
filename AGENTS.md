# AGENTS.md

Guidance for LLM agents working in this repository.

## Project Overview

- **annertech-ddev**: a DDEV add-on with Annertech's per-project workflow (`commands/`, `scripts/`, `nginx/`, Drupal settings snippets). Not a Drupal site.
- Installed into client projects with `ddev add-on get annertech/annertech-ddev`, see `install.yaml`.
- `scripts/templates/claude/AGENTS.md` ships to projects. Keep shared rules in sync.

## Add-on Rules

- Every installed file carries `#ddev-generated` and `#annertech-ddev`.
- Removing or moving a shipped file does not remove it from projects. Add a cleanup to `post_install_actions` that deletes it only while it still has `#ddev-generated`.
- Use the `upsun` CLI, not `platform`, in new code.

## Before you say it is done

Paste the command you ran and its output: `bats tests/test.bats`, `bash -n` / `sh -n`, or a real run (`ddev add-on get /path/to/annertech-ddev` in a scratch project). Without that, it is not verified.

## Commits

- No "Assisted-by" or "Generated with" footers.
- PR descriptions include the install snippet, e.g. `ddev add-on get https://github.com/Annertech/annertech-ddev/tarball/refs/pull/127/head`.

## Code Reviews

Use `gh`. Review the changed code first, list serious pre-existing problems briefly below.

## Communication Style

- Laconic, not cryptic. Lead with the answer, cite file:line or command output.
- Disagree first: what is wrong, what instead, the risk.
- Keep answers small, never respond with an essay.