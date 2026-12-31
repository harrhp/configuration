---
name: test-dsc
description: >
  Validate DSC configuration in this repository. Use when you have
  modified PowerShell modules, DSC YAML files, or dotfiles referenced by DSC.
argument-hint: "[Configuration]"
license: MIT
---

## 1. Validate DSC configuration files

For each modified `configuration.dsc.yaml`, run:

```powershell
Test-ConfigurationValidity <Configuration>
```

from `configuration.psm1`

Expected output: validation passes with no errors. On errors inspect dsc logs

## When done

Report: what was validated, what passed, what failed (if anything), and any
risk the user must know before applying the changes.
