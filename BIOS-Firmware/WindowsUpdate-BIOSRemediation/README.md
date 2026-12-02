<!-- nav:top -->
[Home](../../README.md) / [BIOS and Firmware](../README.md) / **BIOS Updates from Windows Update**

# BIOS Updates from Windows Update

<!-- glance:start -->
> Installs Dell and HP BIOS updates from Microsoft Update and restages packages that installed but never applied.

| | |
|---|---|
| **Type** | Remediation |
| **Runs on** | Device (SYSTEM) |
| **Scripts** | [`BIOSUpdate-Detection.ps1`](BIOSUpdate-Detection.ps1), [`BIOSUpdate-Remediation.ps1`](BIOSUpdate-Remediation.ps1) |
<!-- glance:end -->

An Intune Remediation pair that installs Dell and HP system BIOS updates **from Microsoft Update only**, and recovers BIOS packages that Windows Update installed but the firmware never applied.

## Files

| Script | Version | Role |
|---|---|---|
| `BIOSUpdate-Detection.ps1` | 1.2 | Detection. Decides whether the device needs remediation. |
| `BIOSUpdate-Remediation.ps1` | 1.3 | Remediation. Installs or restages the BIOS. Never restarts the device. |

## Detection: non-compliant (exit 1) when

- Microsoft Update offers a system firmware update matching the device's UEFI system firmware resource (ESRT type 1).
- A BIOS package is installed but was not applied at restart (the BIOS is still on the old version).
- The last UEFI capsule update attempt failed.

It also reads Windows Update policy (GPO and MDM) so blockers show in the output. If Microsoft Update is not registered yet, it scans the default source.

## Remediation

1. Checks power and suspends BitLocker for one restart.
2. Installs the newest firmware update offered for the device's system firmware resource.
3. If a package is installed but not applied (System Firmware device in problem code 10), removes and rescans the device so the capsule is staged again (problem code 14), then suspends BitLocker.
4. Stops after `$MaxRestageAttempts` (default 3) restage attempts for the same package and reports it, so a device that cannot apply the BIOS does not loop forever.

## Intune settings

| Setting | Value |
|---|---|
| Run using logged-on credentials | No (SYSTEM) |
| Run in 64-bit PowerShell | Yes |
| Schedule | Daily, pilot group first |

## Logs

`%ProgramData%\Microsoft\IntuneManagementExtension\Logs\BIOSUpdate-Detection.log` and `BIOSUpdate-Remediation.log` (both roll over at 5 MB).

## Related

- [WUfB Firmware Approval Report](../WUfB-FirmwareApprovalReport/README.md): is the firmware approved in the driver update policy at all?
- [Reset Staged BIOS](../Reset-StagedBIOS/README.md): manual version of the restage step.
- [BIOS Password Detection](../BIOSPassword-Detection/README.md): a BIOS admin password is a common reason a capsule never applies.

---
<!-- nav:end -->
[Back to BIOS and Firmware](../README.md) | [Back to the full index](../../README.md)
