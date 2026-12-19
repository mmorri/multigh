# MultiGH

A CLI tool for managing multiple GitHub profiles. Perfect for consultants and developers who work with multiple clients, each requiring a different GitHub account.

## The Problem

You work with multiple clients, each with their own GitHub organization and account. Switching between git identities manually is error-prone - you might accidentally commit with the wrong email or push with the wrong SSH key.

## The Solution

MultiGH lets you:
1. **Set up profiles once** - each with its own name, email, and SSH key
2. **Assign a profile to each project folder** - run `multigh use <profile>` once per repo
3. **Work normally** - git automatically uses the correct identity

## Installation

### Quick Install

```bash
git clone https://github.com/mmorri/multigh.git
cd multigh
./install.sh
```

This installs `multigh` to `~/.local/bin`. Make sure it's in your PATH:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

Add the line above to your `~/.bashrc` or `~/.zshrc` to make it permanent.

### Manual Install

```bash
cp multigh ~/.local/bin/
chmod +x ~/.local/bin/multigh
```

### Requirements

- bash 4.0+
- git
- jq (`sudo apt install jq` on Debian/Ubuntu)
- ssh-keygen (usually pre-installed)

## Quick Start

```bash
# 1. Initialize MultiGH
multigh init

# 2. Add profiles for each client/account
multigh add client-acme
# Enter: name and email for this GitHub account
# A new SSH key is generated automatically

multigh add client-globex
multigh add personal

# 3. Add the generated SSH keys to each GitHub account
# (The public key is displayed after creating each profile)
# Go to GitHub.com -> Settings -> SSH and GPG keys -> New SSH key

# 4. Test SSH connection
ssh -T git@github.com-client-acme

# 5. Assign profiles to your project folders (do this once per repo)
cd ~/projects/acme-webapp
multigh use client-acme

cd ~/projects/globex-api
multigh use client-globex

# 6. Work normally - git uses the correct identity automatically
cd ~/projects/acme-webapp
git commit -m "fix bug"  # Uses Acme identity + SSH key
git push                 # Pushes with Acme SSH key
```

## Commands

| Command | Description |
|---------|-------------|
| `multigh init` | First-time setup (creates config directories) |
| `multigh add <name>` | Add a new profile (prompts for name/email, generates SSH key) |
| `multigh list` | List all configured profiles |
| `multigh use <name>` | Assign a profile to the current git repository |
| `multigh current` | Show which profile is assigned to current folder |
| `multigh remove <name>` | Remove a profile |
| `multigh default [name]` | Set or show the default profile |
| `multigh help` | Show help message |

## How It Works

### 1. Profile Storage

Profiles are stored in `~/.config/multigh/profiles/profiles.json`:

```json
{
  "profiles": {
    "client-acme": {
      "name": "John Doe",
      "email": "john@acme-corp.com",
      "ssh_key": "/home/john/.ssh/multigh_client-acme"
    },
    "personal": {
      "name": "johndoe",
      "email": "john@personal.com",
      "ssh_key": "/home/john/.ssh/multigh_personal"
    }
  }
}
```

### 2. SSH Key Management

When you add a profile, MultiGH:
- Generates a new ED25519 SSH key pair at `~/.ssh/multigh_<profile_name>`
- Adds an entry to `~/.ssh/config` to route connections through the correct key

SSH config entry:
```
# MultiGH Profile: client-acme
Host github.com-client-acme
    HostName github.com
    User git
    IdentityFile ~/.ssh/multigh_client-acme
    IdentitiesOnly yes
```

### 3. Remote URL Rewriting

When you run `multigh use <profile>`, it:
1. Sets local git config (`user.name`, `user.email`)
2. Updates remote URLs to use the profile's SSH host alias

Example: `git@github.com:acme/repo.git` becomes `git@github.com-client-acme:acme/repo.git`

This ensures SSH uses the correct key for that repository.

## Adding SSH Keys to GitHub

After creating a profile:

1. Copy the public key displayed (or run `cat ~/.ssh/multigh_<name>.pub`)
2. Go to the corresponding GitHub account
3. Navigate to Settings -> SSH and GPG keys
4. Click "New SSH key"
5. Paste the key and save

Test the connection:
```bash
ssh -T git@github.com-<profile_name>
```

## Troubleshooting

### "Permission denied (publickey)"

1. Ensure the SSH public key is added to the correct GitHub account
2. Check key permissions: `chmod 600 ~/.ssh/multigh_*`
3. Debug with: `ssh -vT git@github.com-<profile_name>`

### "Not in a git repository"

The `use` and `current` commands must be run inside a git repository.

### Wrong identity used

Run `multigh current` to check which profile is assigned, then `multigh use <correct-profile>` to fix it.

## File Locations

| Path | Purpose |
|------|---------|
| `~/.config/multigh/` | Configuration directory |
| `~/.config/multigh/profiles/profiles.json` | Profile definitions |
| `~/.ssh/multigh_<name>` | SSH private key |
| `~/.ssh/multigh_<name>.pub` | SSH public key |
| `~/.ssh/config` | SSH config (MultiGH adds entries here) |

## Uninstalling

```bash
# Remove the binary
rm ~/.local/bin/multigh

# Remove configuration (optional)
rm -rf ~/.config/multigh

# Remove SSH keys (optional - list them first)
ls ~/.ssh/multigh_*
rm ~/.ssh/multigh_*

# Remove SSH config entries (manual)
# Edit ~/.ssh/config and remove blocks starting with "# MultiGH Profile:"
```

## License

[MIT + NO CLAUDE License (MITNC-1.0)](LICENSE).
