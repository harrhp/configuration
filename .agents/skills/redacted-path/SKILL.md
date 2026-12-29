---
name: redacted-path
description: >
  Resolve redacted path to user home directory at runtime via environment variable provided by OS.
license: MIT
---

**When to use:** literal paths containing `C:\Users\[REDACTED]` or `/home/[REDACTED]`.

**What to do:** replace `C:\Users\[REDACTED]` with env var:
- Windows: `USERPROFILE`
- Unix/macOS: `HOME`

**Examples:**

PowerShell:
```powershell
$p = Join-Path $env:USERPROFILE 'path\to\file.txt'
```

Bash:
```bash
p="$HOME/path/to/file.txt"
```
