# oh-claude-devcontainers

Reproducible devcontainers for working with Claude Code (or Cline) in **Zed** or **VS Code**.

You pick the pieces you need, such as Go, Java, Node, Helm or draw.io. Each piece is a standard [Dev Container Feature](https://containers.dev/implementors/features/). Every downloaded tool is checked against a pinned sha256 before it is installed.

## What you get

- **A hardened base** (`templates/hardened-claude`): non-root user, the Claude CLI, dropped capabilities, locked-down git, and no credentials in the image.
- **Features** (`src/`): one tool or one editor setup each. Add only what your project needs.
- **A Claude Code plugin** (`plugins/devcontainer-composer`): lets Claude assemble the devcontainer for you.

## Quick start

You need Docker (or Podman) and either VS Code with the Dev Containers extension, Zed, or the [Dev Containers CLI](https://github.com/devcontainers/cli) (`npm install -g @devcontainers/cli`).

1. Apply the base template, and add Features in the same step. `--features` takes a JSON list (the CLI's own option, checked against `@devcontainers/cli` 0.93.0):

       devcontainer templates apply \
         --workspace-folder . \
         --template-id ghcr.io/oh-claude-devcontainers/oh-claude-devcontainers/hardened-claude \
         --template-args '{"model": "claude-sonnet-5-5", "apiKeyEnv": "ANTHROPIC_API_KEY"}' \
         --features '[{"id": "ghcr.io/oh-claude-devcontainers/oh-claude-devcontainers/go:0"}, {"id": "ghcr.io/oh-claude-devcontainers/oh-claude-devcontainers/claude:0", "options": {"editors": "both"}}]'

2. To add Features later, edit `.devcontainer/devcontainer.json` and list them under `features`:

       "features": {
         "ghcr.io/oh-claude-devcontainers/oh-claude-devcontainers/java:0": { "distro": "temurin", "version": "21" }
       }

   You don't need to list dependencies. A Feature's `dependsOn` entries (for example `kotlin` needs `java`, and every tool needs `mise`) are installed automatically and recursively by the Dev Container tooling.

3. Export your API key on the host, then open the folder in your editor and choose **Reopen in Container**:

       export ANTHROPIC_API_KEY=...

The key is read from your host environment. It is never written into a file.

> The `ghcr.io` refs work only after the first publish (`.github/workflows/publish.yml`). Until then, check out this repo and refer to a Feature by its local path under `src/`.

### Let Claude do it

    claude plugin marketplace add oh-claude-devcontainers/oh-claude-devcontainers
    claude plugin install devcontainer-composer@oh-claude-devcontainers

Then ask Claude to set up a devcontainer for your project. The plugin's skill reads the Feature list and applies the steps above.

## Template options

| Option | Default | Meaning |
|---|---|---|
| `model` | `claude-sonnet-5-5` | Model id the Claude CLI uses. |
| `apiKeyEnv` | `ANTHROPIC_API_KEY` | Host variable holding your API key. |

The template has no gateway URL. To route through a gateway, add `ANTHROPIC_BASE_URL` (and a token variable if it needs one) to your own `containerEnv`.

## Features

Each Feature lives in `src/<id>/`. IDs below are what you put after the registry path.

**AI agents.** Both take the option `editors`: `zed`, `vscode` or `both` (default).

| Feature | Adds |
|---|---|
| `claude` | Claude Code. Zed gets the `claude-acp` agent; VS Code gets the Claude Code extension. |
| `cline` | Cline CLI and ACP agent for Zed; the Cline extension for VS Code. State is kept in a named volume. |

**Languages and runtimes**

| Feature | Adds | Needs |
|---|---|---|
| `go` | Go 1.27, gopls, delve. Only 1.27 is offered because the pinned gopls needs Go 1.27 or newer. | |
| `java` | One JDK. Options: `distro` = `temurin`, `corretto` or `zulu`; `version` = `8`, `11`, `17`, `21` or `25`. | |
| `kotlin` | Kotlin compiler | `java` |
| `node` | Node.js. Option `version` = `22`, `24` or `26` (default `26`). ESLint and Prettier for VS Code, Biome for Zed. | |
| `pnpm` | pnpm. Option `version` = `10`, `11` or `12` (default `12`). | |
| `deno` | Deno | |
| `bun` | Bun | |
| `python` | Python and uv, both from the lockfile. Option `version` = `3.11` to `3.15` (default `3.14`). | |
| `zig` | Zig | |

**Framework editor support.** No image layers. They add editor extensions only. Install the framework itself through your project's `package.json`.

| Feature | Zed | VS Code |
|---|---|---|
| `angular` | `angular` | `Angular.ng-template` |
| `vue` | `vue` | `Vue.volar` |
| `react` | none available | `dsznajder.es7-react-js-snippets` |

**Cloud CLIs**

| Feature | Adds | Needs |
|---|---|---|
| `aws-cli` | AWS CLI v2 (`aws`) | |
| `azure-cli` | Azure CLI (`az`), with the Python 3.13 and uv it needs | |
| `gcloud` | Google Cloud CLI (`gcloud`, `bq`, `gsutil`) | |
| `argocd` | Argo CD CLI (`argocd`) | |

**Tools**

| Feature | Adds | Needs |
|---|---|---|
| `helm` | Helm | |
| `kubectl` | kubectl. Option `version` = `1.35` to `1.38` (default `1.38`); pick the line that matches your cluster. | |
| `plantuml` | PlantUML and Graphviz | `java` |
| `drawio` | draw.io desktop, with a headless export command | |
| `shellcheck` | shellcheck | |
| `jq` | jq 1.8.2, the JSON processor | |
| `yq` | yq 4.55.1 (mikefarah, Go): YAML, JSON, XML and TOML. Not the Python wrapper of the same name. | |
| `terraform` | Terraform 1.17.3, with the linters tflint 0.66.0 and trivy 0.77.0, and terraform-docs 0.25.1 | |
| `lua` | Lua 5.1, 5.3, 5.4 or 5.5 (option `version`, default 5.4), LuaRocks 3.13.0, lua-language-server 3.19.4 and StyLua 2.7.0. Needs gcc and make (installed when missing). | |
| `helm-lint` | Basic checks for Helm and Kubernetes manifests: kubeconform 0.8.0 (schema validation), kube-linter 0.8.3 (best practices) and helm-docs 1.16.1 | |
| `make` | GNU make and editor support | |
| `mise` | The installer the other Features use. Added automatically. | |

## How downloads are verified

Tool versions and checksums are not hand-copied into scripts. They live in each Feature's `mise.toml` and `mise.lock`. `mise` checks every download against the lockfile and fails if an entry is missing.

Two exceptions to know about:

- `mise` itself is pinned by sha256 in `src/mise/install.sh`, because it cannot lock itself.
- `gopls` is locked by version only. It has no release binaries, so Go's module checksum database is its integrity check.
- `cline` is an npm package: mise records its version, a dependency digest and provenance, but no per-platform checksum.

## Zed and VS Code

VS Code applies a Feature's editor extensions on its own. Zed reads only `customizations.zed.extensions` from your own `devcontainer.json`, so the extensions a Feature declares for Zed must be copied there. `plugins/devcontainer-composer/skills/devcontainer-composer/files/merge-devcontainer.sh` does this merge (needs `jq` 1.7 or newer).

## Repository layout

    src/<id>/                 One Feature: devcontainer-feature.json, install.sh, mise.toml, mise.lock
    templates/hardened-claude The base template
    plugins/                  The Claude Code plugin
    scripts/lock.sh           Regenerate or check every lockfile
    .github/workflows/        check.yml (PR checks), publish.yml (publish to ghcr.io)

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). To change a tool version:

    $EDITOR src/<id>/mise.toml     # change the version
    sh scripts/lock.sh             # regenerate the lockfiles (needs mise)
    git add src/<id>

## License

[MIT](LICENSE)
