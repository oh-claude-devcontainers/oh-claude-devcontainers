---
name: devcontainer-composer
description: Compose a Claude Code devcontainer for a project from the hardened template and published Dev Container Features, and merge the editor extensions Zed does not read from Feature metadata. Use when creating or porting a project devcontainer.
---

# Composing a devcontainer

This skill describes mechanisms. Which Features exist is read from the collection index at the time of use, never listed here.

## Mechanisms

**Template.** The `hardened-claude` template is the base: non-root user, Claude CLI, hardened run args, git lockdown, managed Claude policy. Copy its `.devcontainer/` into `<repo>/.devcontainer/`. Nothing else in the template is per-tool.

**Feature index.** The published collection index `devcontainer-collection.json` (tag `latest` in the registry) lists every Feature with its options, `customizations`, and dependencies. A local `src/` checkout gives the same data before publishing.

**Feature refs.** Add each chosen Feature to `devcontainer.json` under `features`, keyed by its ref. Published ref: `ghcr.io/oh-claude-devcontainers/oh-claude-devcontainers/<id>:<version>`. Before publishing, a local ref to `./features/<id>` under `.devcontainer/` also works.

**Dependencies.** A Feature's `dependsOn` must be added too, and its `installsAfter` decides order when both are present. Resolve dependencies recursively before writing `features`.

**Editor extensions.** VS Code reads each Feature's `customizations.vscode` and applies it on its own. Zed reads only `customizations.zed.extensions` from the project's `devcontainer.json`. So for every chosen Feature that declares `customizations.zed.extensions`, copy those IDs into the project's `devcontainer.json` `customizations.zed.extensions`. Do this with the merge script below, not by hand.

**Merge script.** `files/merge-devcontainer.sh` merges patch JSON into `devcontainer.json` with jq (>= 1.7). Target values win on scalars, arrays union, and conflicting scalars between patches fail. `--editor <name>` keeps only that editor's entries.

## Apply
1. Install jq on the host (`apt install jq`, or any jq >= 1.7). The merge runs on the host, not in the image.
2. Copy the template's `.devcontainer/` into `<repo>/.devcontainer/`.
3. Pick Features from the index. Add their `dependsOn` closure, then write them under `features`.
4. Build a patch from each chosen Feature's `customizations.zed.extensions`, and merge it: `sh files/merge-devcontainer.sh --editor zed <repo>/.devcontainer/devcontainer.json <patch>...`.
5. Set the template options when applying it: `model` (the model id the Claude CLI uses) and `apiKeyEnv` (the host variable holding the API key; it is passed to the container as `ANTHROPIC_API_KEY`). Then review `name`, workspace paths and `safe.directory`, and the `mounts` volume name. The template contains no gateway URL and no key. Never hardcode a real key.
6. `.gitignore` must not ignore `.devcontainer/`.
7. Validate: `python3 -I -m json.tool` on each JSON file. Build with `docker build` or `devcontainer build` if available; otherwise say so.

## Security baseline
- `--cap-drop=ALL`, `no-new-privileges`, `privileged: false`, `capAdd: []`. Keep these; Features can add capabilities but cannot remove them.
- Git: `GIT_CONFIG_GLOBAL=/dev/null`, no credential helper, `GIT_TERMINAL_PROMPT=0`, `SSH_AUTH_SOCK` blanked.
- Bypass-permissions is honored only from user or managed settings, so it stays in the template's `managed-settings.json`.
- Feature binaries are checked against a pinned sha256 in their `install.sh`. Prefer Features that do the same.
