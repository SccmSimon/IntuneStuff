<!-- nav:top -->
[Home](../../README.md) / [BIOS and Firmware](../README.md) / **HP BIOS Update (Remediation)**

# HP BIOS Update (Remediation)

<!-- glance:start -->
> Targeted HP CMSL BIOS update for chosen models, as an Intune remediation script.

| | |
|---|---|
| **Type** | Remediation |
| **Runs on** | Device (SYSTEM) |
| **Scripts** | [`HPBIOS-Remediation.ps1`](HPBIOS-Remediation.ps1) |
<!-- glance:end -->

`HPBIOS-Remediation.ps1` stages the latest HP BIOS on chosen HP models using HP CMSL. It is built as the remediation half of an Intune Remediation, for models where HP does not publish BIOS updates to Windows Update.

## What it does

1. Checks the device is an HP and, if `$TargetModels` is set, one of the listed models.
2. Installs HP CMSL if it is missing (optional).
3. Checks power: on AC with at least 50% battery, or no battery.
4. Finds the latest BIOS HP publishes for the platform and compares it with the running BIOS.
5. Suspends BitLocker for one restart and stages the BIOS. It flashes at the next restart.
6. Writes a marker file so a staged BIOS is not staged again on every run.

It never restarts the device.

## Settings (top of script)

| Variable | Default | Purpose |
|---|---|---|
| `$TargetModels` | One example model | Models to act on. `@()` means every HP model. |
| `$InstallCmslIfMissing` | `$true` | Set `$false` if HP CMSL is deployed separately. |
| `$BiosPassword` | `''` | Leave empty unless a model needs it. |
| `$MinBatteryPercent` | `50` | Minimum charge before staging. |

## Intune settings

| Setting | Value |
|---|---|
| Detection script | Any check that exits 1 when the BIOS is behind, for example [`Detect-WUFirmwareStatus.ps1`](../WUFirmwareStatus-Detection/README.md) or a model-specific version check |
| Remediation script | `HPBIOS-Remediation.ps1` |
| Run using logged-on credentials | No (SYSTEM) |
| Run in 64-bit PowerShell | Yes |

## Logs

- `%ProgramData%\Microsoft\IntuneManagementExtension\Logs\HPBIOS-Remediation.log` (rolls over at 5 MB)
- `%ProgramData%\Microsoft\IntuneManagementExtension\Logs\HPBIOS-Staged.json` (marker for a staged BIOS)

## Notes

- For estate-wide HP BIOS updates, the [Win32 app version](../HP-BIOSUpdate-Win32App/README.md) is the better fit. This script suits a targeted fix for one or two models.

---
<!-- nav:end -->
[Back to BIOS and Firmware](../README.md) | [Back to the full index](../../README.md)
