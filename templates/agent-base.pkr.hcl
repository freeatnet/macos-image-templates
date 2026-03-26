packer {
  required_plugins {
    tart = {
      version = ">= 1.12.0"
      source  = "github.com/cirruslabs/tart"
    }
  }
}

variable "vm_name" {
  type = string
}

source "tart-cli" "tart" {
  vm_name      = "${var.vm_name}"
  cpu_count    = 4
  memory_gb    = 8
  disk_size_gb = 50
  ssh_password = "admin"
  ssh_username = "admin"
  ssh_timeout  = "120s"
}

build {
  sources = ["source.tart-cli.tart"]

  provisioner "file" {
    source      = "data/limit.maxfiles.plist"
    destination = "~/limit.maxfiles.plist"
  }

  provisioner "shell" {
    inline = [
      "echo 'Configuring maxfiles...'",
      "sudo mv ~/limit.maxfiles.plist /Library/LaunchDaemons/limit.maxfiles.plist",
      "sudo chown root:wheel /Library/LaunchDaemons/limit.maxfiles.plist",
      "sudo chmod 0644 /Library/LaunchDaemons/limit.maxfiles.plist",
      "echo 'Disabling spotlight...'",
      "sudo mdutil -a -i off",
    ]
  }

  # Create a symlink for bash compatibility
  provisioner "shell" {
    inline = [
      "touch ~/.zprofile",
      "ln -s ~/.zprofile ~/.profile",
    ]
  }

  provisioner "shell" {
    inline = [
      "/bin/bash -c \"$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\"",
      "echo \"export LANG=en_US.UTF-8\" >> ~/.zprofile",
      "echo 'eval \"$(/opt/homebrew/bin/brew shellenv)\"' >> ~/.zprofile",
      "echo \"export HOMEBREW_NO_AUTO_UPDATE=1\" >> ~/.zprofile",
      "echo \"export HOMEBREW_NO_INSTALL_CLEANUP=1\" >> ~/.zprofile",
    ]
  }

  provisioner "shell" {
    inline = [
      "source ~/.zprofile",
      "brew --version",
      "brew update",
      "brew install wget unzip zip ca-certificates cmake gcc git-lfs jq yq ripgrep fd gh",
      "brew install curl || true", // doesn't work on Monterey
      "brew install --cask git-credential-manager",
      "brew install --cask iterm2",
      "brew install --cask google-chrome",
      "git lfs install",
      "sudo softwareupdate --install-rosetta --agree-to-license"
    ]
  }

  // Add GitHub to known hosts (SSH/git over SSH without host key prompts)
  // Similar to https://github.com/actions/runner-images/blob/main/images/macos/scripts/build/configure-ssh.sh
  provisioner "shell" {
    inline = [
      "mkdir -p ~/.ssh"
    ]
  }
  provisioner "file" {
    source      = "data/github_known_hosts"
    destination = "~/.ssh/known_hosts"
  }

  provisioner "shell" {
    inline = [
      "source ~/.zprofile",
      "brew install libyaml", # https://github.com/rbenv/ruby-build/discussions/2118
      "brew install rbenv",
      "echo 'if which rbenv > /dev/null; then eval \"$(rbenv init -)\"; fi' >> ~/.zprofile",
      "brew install mise",
      "source ~/.zprofile",
      "rbenv install 2.7.8", // latest 2.x.x before EOL
      "rbenv install -l | grep -v - | tail -2 | xargs -L1 rbenv install",
      "rbenv global $(rbenv install -l | grep -v - | tail -1)",
      "gem install bundler",
    ]
  }
  provisioner "shell" {
    inline = [
      "source ~/.zprofile",
      "brew install node@24",
      "echo 'export PATH=\"/opt/homebrew/opt/node@24/bin:$PATH\"' >> ~/.zprofile",
      "source ~/.zprofile",
      "node --version",
      "npm install --global yarn",
      "yarn --version",
    ]
  }

  // Go (Homebrew) and Rust (official rustup — https://www.rust-lang.org/tools/install): native CLIs and agent deps.
  provisioner "shell" {
    inline = [
      "source ~/.zprofile",
      "brew install go",
      "go version",
      // Same installer rust-lang.org documents; -y is non-interactive default (stable toolchain).
      "curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --default-toolchain stable",
      // rustup puts rustc/cargo in ~/.cargo/bin; ~/.cargo/env sets PATH. Ensure zsh login shells load it.
      "echo 'source \"$HOME/.cargo/env\"' >> ~/.zprofile",
      "source \"$HOME/.cargo/env\"",
      "rustc --version",
      "cargo --version",
    ]
  }

  provisioner "shell" {
    inline = [
      "sudo safaridriver --enable",
    ]
  }

  // Cloud vendor CLIs: agents and automation often read runtime secrets (AWS Secrets
  // Manager, GCP Secret Manager), use S3/GCS, and call cloud APIs—install CLIs here so auth is only
  // supplied at runtime (env, mounted keys, or federation), never baked into the image.
  provisioner "shell" {
    inline = [
      "source ~/.zprofile",
      // aws: CLI for Secrets Manager, S3, STS, etc.
      "brew install awscli",
      // Google Cloud CLI (Homebrew cask google-cloud-sdk → gcloud-cli); append share/bin per brew caveats
      // so binaries added later via `gcloud components install` are on PATH.
      "brew install --cask google-cloud-sdk",
      "echo 'export PATH=\"/opt/homebrew/share/google-cloud-sdk/bin:$PATH\"' >> ~/.zprofile",
    ]
  }

  # Enable UI automation, see https://github.com/cirruslabs/macos-image-templates/issues/136
  provisioner "shell" {
    script = "scripts/automationmodetool.expect"
  }

  // Dock: only Finder, Google Chrome, and iTerm (defaults + killall Dock; no dockutil).
  provisioner "shell" {
    script = "scripts/configure-dock.sh"
  }

  // Health checks
  provisioner "shell" {
    inline = [
      "source ~/.zprofile",
      "test -f ~/.ssh/known_hosts",
      "brew list --cask iterm2",
      "brew list --cask google-chrome",
      "brew list --cask google-cloud-sdk",
      "aws --version",
      "gcloud --version",
      "go version",
      "rustc --version",
      "cargo --version",
    ]
  }

  // Guest agent for Tart VMs
  provisioner "file" {
    source      = "data/tart-guest-daemon.plist"
    destination = "~/tart-guest-daemon.plist"
  }
  provisioner "file" {
    source      = "data/tart-guest-agent.plist"
    destination = "~/tart-guest-agent.plist"
  }
  provisioner "shell" {
    inline = [
      # Install Tart Guest Agent
      "source ~/.zprofile",
      "brew install cirruslabs/cli/tart-guest-agent",

      # Install daemon variant of the Tart Guest Agent
      "sudo mv ~/tart-guest-daemon.plist /Library/LaunchDaemons/org.cirruslabs.tart-guest-daemon.plist",
      "sudo chown root:wheel /Library/LaunchDaemons/org.cirruslabs.tart-guest-daemon.plist",
      "sudo chmod 0644 /Library/LaunchDaemons/org.cirruslabs.tart-guest-daemon.plist",

      # Install agent variant of the Tart Guest Agent
      "sudo mv ~/tart-guest-agent.plist /Library/LaunchAgents/org.cirruslabs.tart-guest-agent.plist",
      "sudo chown root:wheel /Library/LaunchAgents/org.cirruslabs.tart-guest-agent.plist",
      "sudo chmod 0644 /Library/LaunchAgents/org.cirruslabs.tart-guest-agent.plist",
    ]
  }

  # Update TCC.db and allow automation tools
  provisioner "shell" {
    script = "scripts/update-tcc-database.sh"
  }
}
