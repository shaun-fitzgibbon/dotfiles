# My Dotfiles setup

## things to install

### Run chezmoi script to install everything

```sh

# Install xcode utilities
xcode-select --install

# Install Brew
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"


# Install an apply chezmoi repo
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply $GITHUB_USERNAME
# or
brew install chezmoi
chezmoi init --apply https://github.com/$GITHUB_USERNAME/dotfiles.git
```

## Public repository: credentials and personal data

On each clone, install [Gitleaks](https://github.com/gitleaks/gitleaks) (`brew install gitleaks` on macOS), then enable the repository's pre-commit hook:

```sh
git -C "$(chezmoi source-path)" config --local core.hooksPath .githooks
```

The hook scans staged changes and redacts matches. GitHub push protection is a second check for supported credentials. Review `git diff --cached` locally before committing: neither scanner can reliably spot private email addresses, hostnames, or other personal details. Use your GitHub `noreply` address for this repository if you want to keep your email out of new commit metadata.

Keep API keys and passwords in Dashlane. For apps that can read environment variables, prefer [Dashlane CLI injection](https://support.dashlane.com/hc/en-us/articles/12790137108626-Dashlane-Command-Line-Interface-CLI) at launch. If an app needs a credentials file, follow the existing AWS example: commit only a [chezmoi Dashlane template](https://www.chezmoi.io/user-guide/password-managers/dashlane/) with the `private_` source prefix. Treat the rendered file as plaintext; don't run `chezmoi re-add` on it or share rendered diffs. Local-only `.env` files and `~/.config/local-secrets/` are excluded from chezmoi.

## Programs I manually install

- excel
- word
- vbcables
- mac mouse fix
- Photoshop
- Illustrator
- In-design
- mssql workbench
