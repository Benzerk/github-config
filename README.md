# GitHub Configuration

Centralized management of GitHub repository configurations.

This repository follows a GitOps approach to manage GitHub settings
through version-controlled configuration files.

## Features

- Repository Rulesets
- Repository labels
- Repository settings
- GitHub Actions automation

## Requirements

- GitHub CLI
- jq
- Bash
- GitHub Personal Access Token or GitHub App

## Authentication

Authenticate using GitHub CLI:

    gh auth login

## Configuration

Repositories are defined in:

    config/targets.json

Rulesets are stored in:

    config/rulesets/

Labels are stored in:

    config/labels/

## Usage

Validate configurations:

    ./scripts/validate.sh

Apply Rulesets:

    ./scripts/apply-rulesets.sh

## Security

Never commit GitHub tokens or other secrets.

Use GitHub Actions Secrets or a GitHub App
for automated operations.

## License

This repository uses the MIT License. See [LICENSE](LICENSE).
