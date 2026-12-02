<!-- nav:top -->
[Home](../../README.md) / [BIOS and Firmware](../README.md) / **Dell BIOS Update**

# Dell BIOS Update

<!-- glance:start -->
> Win32 app that stages the latest Dell BIOS with Dell Command | Update. No models or versions hard coded.

| | |
|---|---|
| **Type** | Win32 app |
| **Runs on** | Device (SYSTEM) |
| **Scripts** | [`Detect-DellBIOS.ps1`](Detect-DellBIOS.ps1), [`Install-DellBIOS.ps1`](Install-DellBIOS.ps1), [`Requirement-DellBIOS.ps1`](Requirement-DellBIOS.ps1), [`Uninstall-DellBIOS.ps1`](Uninstall-DellBIOS.ps1) |
<!-- glance:end -->

Intune Win32 app that keeps Dell devices on the latest BIOS Dell publishes for their model, using Dell Command | Update (DCU). No model or version is hard coded: DCU works out the latest BIOS from Dell's catalogue at run time.

## Files

| File | Role in the Win32 app |
|---|---|
| `Install-DellBIOS.ps1` | Install command. Installs DCU (bundled in the package) if missing, then stages the latest BIOS with `dcu-cli`. |
| `Detect-DellBIOS.ps1` | Detection rule. Detected when DCU is installed and the BIOS is at the latest version DCU offers (or a newer BIOS is staged). |
| `Requirement-DellBIOS.ps1` | Requirement rule. Returns `Applicable` on Dell devices only. |
| `Uninstall-DellBIOS.ps1` | Uninstall command. Removes the app's state files. Keeps DCU unless `-RemoveDCU` is passed. Never rolls back the BIOS. |

## How it works

1. **Requirement** stops the app installing on anything that is not a Dell.
2. **Install** checks power (on AC, battery at least 50%), installs DCU if needed, then runs a DCU BIOS scan and apply. The BIOS is staged and flashes at the next restart.
3. **Detection** compares the running BIOS with the latest version from a DCU scan, cached for 12 hours so detection stays fast. A staged-but-not-yet-applied BIOS counts as detected so Intune does not loop.
4. Intune handles the restart from the `3010` return code. The scripts never restart the device.

## BIOS passwords

If a model has a BIOS admin password set, generate an encrypted password file with `dcu-cli /generateEncryptedPassword`, add it to the package as `BiosPassword.txt`, and pass the key on the install command line:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Install-DellBIOS.ps1 -EncryptionKey "YourKey1"
```

The password is never in plain text in the package, the command line or the logs.

## Intune settings

| Setting | Value |
|---|---|
| Install command | `%SystemRoot%\sysnative\WindowsPowerShell\v1.0\powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Install-DellBIOS.ps1` |
| Uninstall command | `%SystemRoot%\sysnative\WindowsPowerShell\v1.0\powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Uninstall-DellBIOS.ps1` |
| Install behaviour | System |
| Device restart behaviour | Determine behaviour based on return codes |
| Requirement rule | Script `Requirement-DellBIOS.ps1`, output String, Equals `Applicable`, 64-bit |
| Detection rule | Custom script `Detect-DellBIOS.ps1`, 64-bit |
| Package contents | The four scripts, the DCU installer and, if needed, `BiosPassword.txt` |

## Return codes

| Code | Meaning | Intune type |
|---|---|---|
| 0 | Already current, or model not supported | Success |
| 3010 | BIOS staged, restart needed | Soft reboot |
| 1618 | Power not ready or DCU busy | Retry |
| 1 | Failed (see log) | Failed |

## Logs

All in `%ProgramData%\Microsoft\IntuneManagementExtension\Logs`, so **Collect diagnostics** picks them up.

| File | Written by |
|---|---|
| `DellBIOS-Win32Install.log` | Install |
| `DellBIOS-DCU.log` | DCU output from the install |
| `DellBIOS-Detection.log` | Detection |
| `DellBIOS-Win32Uninstall.log` | Uninstall |
| `DellBIOS-Latest.html`, `DellBIOS-Staged.html` | State files shared by detection and install (readable HTML table with embedded JSON) |

## Notes

- BitLocker is handled by DCU (`-autoSuspendBitLocker=enable`), which suspends protection for the flash.
- Uninstalling the app does not downgrade the BIOS. A flashed BIOS stays at its new version.
- Pilot every new BIOS on a small group of each model before wide assignment.

---
<!-- nav:end -->
[Back to BIOS and Firmware](../README.md) | [Back to the full index](../../README.md)
