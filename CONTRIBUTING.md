# Adding or changing a script

This is mostly a personal collection, but issues and suggestions are welcome. The notes below keep it consistent.

## Where things go

1. Pick the management area folder (`Windows-Update`, `BIOS-Firmware`, `Applications`, `Security`, `Qualys`, `Intune`, `Entra-ID`, `Windows-Maintenance`). Add a new area only when a solution clearly fits none of them.
2. Create one folder per solution, named `<Product>-<WhatItDoes>`, for example `Chrome-ForceUpdate`.
3. Keep scripts that deploy together in the same folder: detection and remediation pairs, and the install, detection, requirement and uninstall scripts of a Win32 app.
4. Put long-form guides in a `docs/` subfolder, as Markdown (so GitHub renders them) and optionally Word.

## Every solution folder needs

- A `README.md` with: what it does, files, settings, deployment (Intune settings table), output and logs, exit codes, notes.
- Comment-based help or a header block in each script: purpose, version, exit codes.
- A `$ScriptVersion` (or `Version :` line in the header) that is bumped on every change.

## Script conventions

- Device scripts: Windows PowerShell 5.1, run as SYSTEM in 64-bit PowerShell.
- Log to `%ProgramData%\Microsoft\IntuneManagementExtension\Logs`.
- Intune Remediations: exit 0 = compliant, exit 1 = non-compliant. Keep `Write-Output` short (the report column is limited to 2,048 characters).
- No tenant IDs, secrets, internal hostnames, real device names or customer names. Use parameters and `contoso.onmicrosoft.com` style examples.
- Never restart a device from a script. Return 3010 and let Intune handle it.

## Before you commit

```powershell
Invoke-ScriptAnalyzer -Path . -Recurse -Settings .\PSScriptAnalyzerSettings.psd1
```

Then add the solution to the area README and the root README index.
