<!-- nav:top -->
[Home](../../README.md) / [BIOS and Firmware](../README.md) / **HP BIOS Update**

# HP BIOS Update

<!-- glance:start -->
> Win32 app that stages the latest HP BIOS with HP CMSL. No models or versions hard coded.

| | |
|---|---|
| **Type** | Win32 app |
| **Runs on** | Device (SYSTEM) |
| **Scripts** | [`Detect-HPBIOS.ps1`](Detect-HPBIOS.ps1), [`Install-HPBIOS.ps1`](Install-HPBIOS.ps1), [`Requirement-HPBIOS.ps1`](Requirement-HPBIOS.ps1), [`Uninstall-HPBIOS.ps1`](Uninstall-HPBIOS.ps1) |
<!-- glance:end -->

Intune Win32 app that keeps HP devices on the latest BIOS HP publishes for their platform, using the HP Client Management Script Library (HP CMSL). No model or version is hard coded: the target comes from HP at run time.

## Files

| File | Role in the Win32 app |
|---|---|
| `Install-HPBIOS.ps1` | Install command (v2.2). Installs HP CMSL (bundled) for all users, then stages the latest BIOS for the platform. |
| `Detect-HPBIOS.ps1` | Detection rule. Detected when HP CMSL is installed and the BIOS is at the latest HP version (or a newer BIOS is staged). |
| `Requirement-HPBIOS.ps1` | Requirement rule. Returns `Applicable` on HP devices only. |
| `Uninstall-HPBIOS.ps1` | Uninstall command. Removes HP CMSL and the state files. `-KeepCMSL` removes the state files only. Never rolls back the BIOS. |

## How it works

1. **Requirement** stops the app installing on anything that is not an HP.
2. **Install** checks power (on AC, battery at least 50%), installs HP CMSL if needed, looks up the latest BIOS for the platform and stages it with BitLocker suspended for one restart.
3. **Detection** compares the running BIOS with the latest HP version, cached for 12 hours. A staged BIOS counts as detected so Intune does not loop.
4. Intune handles the restart from the `3010` return code. The scripts never restart the device.

## Intune settings

| Setting | Value |
|---|---|
| Install command | `%SystemRoot%\sysnative\WindowsPowerShell\v1.0\powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Install-HPBIOS.ps1` |
| Uninstall command | `%SystemRoot%\sysnative\WindowsPowerShell\v1.0\powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Uninstall-HPBIOS.ps1` |
| Install behaviour | System |
| Device restart behaviour | Determine behaviour based on return codes |
| Requirement rule | Script `Requirement-HPBIOS.ps1`, output String, Equals `Applicable`, 64-bit |
| Detection rule | Custom script `Detect-HPBIOS.ps1`, 64-bit |
| Package contents | The four scripts and the HP CMSL installer |

If a model needs a BIOS password, pass `-BiosPassword` on the install command. Prefer leaving it empty and clearing passwords through your BIOS management process instead.

## Return codes

| Code | Meaning | Intune type |
|---|---|---|
| 0 | Already current, or platform not supported | Success |
| 3010 | BIOS staged, restart needed | Soft reboot |
| 1618 | Power not ready | Retry |
| 1 | Failed (see log) | Failed |

## Logs

All in `%ProgramData%\Microsoft\IntuneManagementExtension\Logs`.

| File | Written by |
|---|---|
| `HPBIOS-Win32Install.log` | Install |
| `HPBIOS-Detection.log` | Detection |
| `HPBIOS-Win32Uninstall.log` | Uninstall |
| `HPBIOS-Latest.html`, `HPBIOS-Staged.html` | State files shared by detection and install |

## Notes

- The uninstall reads HP CMSL's own module manifest so modules added in later CMSL versions are removed too.
- HP often blocks BIOS downgrades for security fixes, so the uninstall deliberately leaves the BIOS alone.
- See also [HP BIOS Update (Remediation)](../HP-BIOSUpdate-Remediation/README.md) for a remediation-based alternative aimed at specific models.

---
<!-- nav:end -->
[Back to BIOS and Firmware](../README.md) | [Back to the full index](../../README.md)
