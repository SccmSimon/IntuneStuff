<!-- nav:top -->
[Home](../../README.md) / [BIOS and Firmware](../README.md) / **Windows Update Firmware Status**

# Windows Update Firmware Status

<!-- glance:start -->
> Reports whether Windows Update delivered the BIOS, and why not if it failed or is stuck.

| | |
|---|---|
| **Type** | Detection |
| **Runs on** | Device (SYSTEM) |
| **Scripts** | [`Detect-WUFirmwareStatus.ps1`](Detect-WUFirmwareStatus.ps1) |
<!-- glance:end -->

`Detect-WUFirmwareStatus.ps1` (v1.1) reports whether Windows Update has delivered system firmware (BIOS) to a device, and if not, why. Read-only. Works for any vendor because it only looks at what Windows sees.

It is also the data source for the device-level columns in the [WUfB Firmware Approval Report](../WUfB-FirmwareApprovalReport/README.md).

## What it checks

1. **UEFI ESRT** (`HKLM\HARDWARE\UEFI\ESRT`): is there a system firmware resource, its version, and the result of the last capsule attempt.
2. **System Firmware device** in Device Manager: present, its version and problem code.
3. **Windows Update history:** the last firmware update and whether it succeeded.
4. **Windows Update scan:** firmware offered but not installed.
5. **Restart pending.**

## Exit codes

Exit 1 (issue) when any of these is true, otherwise exit 0:

- No system firmware resource (capsule updates disabled or not supported)
- The last capsule update attempt failed
- Firmware installed by Windows Update but not applied (BIOS still on the old version)
- The last Windows Update firmware install failed within `$FailLookbackDays` (default 30) with no later success
- A firmware update is offered but not installed
- The Windows Update scan failed

## Output

One line for the Intune report (pre-remediation detection output column), for example:

```text
ISSUE: Firmware offered, not installed | Model=Dell Inc. Precision 7560; BIOS=1.34.0; ...
```

## Intune settings

| Setting | Value |
|---|---|
| Detection script | `Detect-WUFirmwareStatus.ps1` |
| Remediation script | None |
| Run using logged-on credentials | No (SYSTEM) |
| Run in 64-bit PowerShell | Yes |
| Schedule | Daily |
| Name | Include "Firmware" so the report finds it by default |

Log: `%ProgramData%\Microsoft\IntuneManagementExtension\Logs\WUFirmware-Detection.log`

---
<!-- nav:end -->
[Back to BIOS and Firmware](../README.md) | [Back to the full index](../../README.md)
