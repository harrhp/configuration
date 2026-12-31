# Agent Documentation

## Agent Instruction
- Always use `ponytail` skill.
- Always use `redacted-path` skill.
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
| `src/configurations/devices/` | Complete configuration for the device. Consists of features and resources |
| `src/configurations/features/` | Feature is a set of resources for a specific functionality |
| `src/resources/` | Local DSC resources |
| `configuration.psm1` | Wrappers around PSDSC to work with configurations |
| `files/` | Shared files used by DSC resources and dotfiles `install.sh` script |

## Windows

### Conventions

- Use only native dsc v3 resources

## Testing

- Use the `test-dsc` skill  to validate modifications to this repository

## Security considerations

- Never apply configurations without user approval
- Resources run with user account rights
- Every 3rd party (non-Microsoft and not from this repo) module/resource must be reviewed for malicious code before it is added
