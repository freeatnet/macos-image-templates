## Prerequisites

Install [Packer](https://developer.hashicorp.com/packer) and the [Tart CLI](https://tart.run/). From the repository root, run `packer init` once per template file (or before the first `packer build` for that file) so the Tart plugin is installed.

## Building Vanilla Image

To build `macos-sonoma-vanilla` (replace `sonoma` with `sequoia`, `tahoe`, etc. as needed):

```bash
packer init templates/vanilla-sonoma.pkr.hcl
packer build templates/vanilla-sonoma.pkr.hcl
```

The resulting Tart VM is typically named `sonoma-vanilla` (derived from the template).

Optionally, SIP can be disabled for each image by running the following commands:

```bash
packer init templates/disable-sip.pkr.hcl
packer build -var vm_name=sonoma-vanilla templates/disable-sip.pkr.hcl
```

Use `disable-sip-with-username.pkr.hcl` instead when your macOS version’s vanilla template expects it (see `.ci/cirrus.base.yml` for the mapping used in CI).

## Building Base Image

```bash
packer init templates/base.pkr.hcl
packer build -var vm_name=sonoma-vanilla templates/base.pkr.hcl
```

`vm_name` must match an existing local Tart VM (often the output of the vanilla + disable-SIP steps above).

## Building Agent Base Image

The `agent-base` template is the same starting point as `base` (vanilla VM + SIP disabled as needed) but omits GitHub Actions runner, GitLab Runner, Buildkite agent, and OTel CLI. It still installs **GitHub SSH host keys** for `git`/SSH to GitHub, and pre-installs **iTerm2** and **Google Chrome**. It is not built or published by CI in this repo; build it locally when you need a desktop-oriented agent VM.

```bash
packer init templates/agent-base.pkr.hcl
packer build -var vm_name=sonoma-vanilla templates/agent-base.pkr.hcl
```

For ideas on extra packages useful for agent-style automation (e.g. OpenClaw-like workloads), see [docs/agent-software-recommendations.md](docs/agent-software-recommendations.md).

## Building Xcode Image

```bash
packer init templates/xcode.pkr.hcl
packer build -var macos_version=sonoma -var 'xcode_version=["15.4"]' templates/xcode.pkr.hcl
```

`xcode_version` is a list in the template; use shell-appropriate quoting so Packer receives JSON-like list syntax (the example above works in bash and zsh).