# Software recommendations for agent-style macOS VMs

This list complements the [`agent-base`](../templates/agent-base.pkr.hcl) image. Use it to decide what to install for workloads similar to desktop/browser automation agents (e.g. OpenClaw-like setups). Each entry is marked **core** (broadly useful) or **optional** (depends on your stack).

## Browser, UI automation, and debugging

| Tool | Tier | Rationale |
|------|------|-----------|
| [Google Chrome](https://formulae.brew.sh/cask/google-chrome) | **core** | Primary target for many web automations and extensions; distinct from Safari for reproducible behavior. |
| [iTerm2](https://formulae.brew.sh/cask/iterm2) | **core** | Better terminal UX for interactive debugging and long-running agent logs. |
| Safari + `safaridriver` | **core** | Already enabled in base-style images; useful for WebKit-specific flows. |

## CLI productivity and observability

| Tool | Tier | Rationale |
|------|------|-----------|
| `git`, `gh`, `git-lfs`, `jq`, `yq` | **core** | Already on `agent-base`; essential for repos, APIs, and structured config. |
| `wget`, `curl`, `unzip`, `zip` | **core** | Fetch artifacts and unpack bundles reliably in scripts. |
| [ripgrep](https://formulae.brew.sh/formula/ripgrep) (`rg`) | **core** | Fast codebase search from the shell or agent scripts. |
| [fd](https://formulae.brew.sh/formula/fd) | **optional** | User-friendly `find` alternative for locating files in automation. |
| [bat](https://formulae.brew.sh/formula/bat) | **optional** | Readable file previews when debugging agent output. |
| [htop](https://formulae.brew.sh/formula/htop) or [btop](https://formulae.brew.sh/formula/btop) | **optional** | Live resource view when tuning concurrency or spotting runaway processes. |
| [mitmproxy](https://formulae.brew.sh/formula/mitmproxy) | **optional** | Inspect or replay HTTP(S) when debugging agent network behavior (use with care and policy). |

## Language runtimes and package managers

| Tool | Tier | Rationale |
|------|------|-----------|
| Node.js + `yarn` | **core** | Already on `agent-base`; common for JS/TS agents and tooling. |
| `rbenv`, `mise`, Ruby + `bundler` | **core** | Already on `agent-base`; supports Ruby ecosystems and polyglot version management. |
| [Go](https://formulae.brew.sh/formula/go) | **core** | On `agent-base` via Homebrew (`brew install go`). |
| Rust (`rustup`, stable) | **core** | On `agent-base` via the installer [documented by rust-lang.org](https://www.rust-lang.org/tools/install) (`curl … sh.rustup.rs | sh -s -- -y`); `~/.cargo/env` is sourced from `~/.zprofile`. |
| [Python](https://formulae.brew.sh/formula/python@3.12) (or `uv` / `pipx`) | **optional** | Many automation and ML-adjacent scripts are Python-first. |

## Security, identity, and network diagnostics

| Tool | Tier | Rationale |
|------|------|-----------|
| `ca-certificates`, `cmake`, `gcc` | **core** | Already on `agent-base`; builds native extensions and TLS-heavy tooling. |
| [Google Cloud CLI](https://formulae.brew.sh/cask/gcloud-cli) (`brew install --cask google-cloud-sdk`) | **core** | On `agent-base`; `gcloud`, `gsutil`, `bq`, and Secret Manager / ADC workflows. Homebrew’s caveat: prepend `/opt/homebrew/share/google-cloud-sdk/bin` to `PATH` (already added in `~/.zprofile` in the template) so binaries installed later via `gcloud components` are found. |
| [gnupg](https://formulae.brew.sh/formula/gnupg) | **optional** | Verify signatures and manage keys for trusted artifacts. |
| [1password-cli](https://formulae.brew.sh/cask/1password-cli) or similar | **optional** | Inject secrets without baking them into the image (prefer secret stores over static images). |
| `openssl` (often via brew) | **optional** | Debug TLS handshakes and cert issues when agents call APIs. |

## Optional AI / coding assistants

Install only if your policy allows and you need them inside the VM.

| Tool | Tier | Rationale |
|------|------|-----------|
| [Codex CLI](https://formulae.brew.sh/formula/codex) | **optional** | Terminal-oriented coding assistance (also used in the Xcode template in this repo). |
| [Claude Code](https://formulae.brew.sh/cask/claude-code) (cask) | **optional** | Anthropic’s IDE-oriented workflow when paired with supported editors. |
| Editor casks ([Cursor](https://formulae.brew.sh/cask/cursor), [VS Code](https://formulae.brew.sh/cask/visual-studio-code), etc.) | **optional** | Human-in-the-loop debugging on the same VM as the agent. |

## Tart / VM integration

| Tool | Tier | Rationale |
|------|------|-----------|
| [tart-guest-agent](https://github.com/cirruslabs/tart-guest-agent) | **core** | Already installed in these templates; improves host–guest integration under Tart. |

---

When extending `agent-base`, prefer small, repeatable `brew install` lines in a forked Packer template or a post-boot script so you can rebuild images deterministically.
