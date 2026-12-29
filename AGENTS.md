# Agent Documentation

## Agent Instruction
- Format files after edit

## Repository purpose

- Configure Windows 11 PCs declaratively as code via dsc v3
- Configure dotfiles in Devcontainer/WSL

## Key files

| File/Directory | Purpose |
|------|---------|
| `install.ps1` | Windows installer entry point. Pull latest changes and applies them via `configuration.psm1` module |
| `install.sh` | Linux installer entry point |
| `src/powershell/modules/` | Local powershell modules |
| `src/configurations/` | DSC configurations |
| `src/resources/` | Local DSC resources |
| `files/` | Shared files used by DSC resources and dotfiles `install.sh` script |

## Conventions

- Use dsc version 3.3
- Use only native dsc v3 resources

## Security considerations

- Never apply configurations without user approval
- Resources run with user account rights
- Every 3rd party (non-Microsoft and not from this repo) module/resource must be reviewed for malicious code before it is added
