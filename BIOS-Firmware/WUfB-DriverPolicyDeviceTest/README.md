<!-- nav:top -->
[Home](../../README.md) / [BIOS and Firmware](../README.md) / **WUfB Driver Policy Device Test**

# WUfB Driver Policy Device Test

<!-- glance:start -->
> Diagnoses why a device assigned to a driver update policy is not a member of it in the WUfB deployment service.

| | |
|---|---|
| **Type** | Admin script |
| **Runs on** | Admin workstation |
| **Scripts** | [`Test-WUfBDriverPolicyDevice.ps1`](Test-WUfBDriverPolicyDevice.ps1) |
<!-- glance:end -->

`Test-WUfBDriverPolicyDevice.ps1` diagnoses why a device assigned to an Intune driver update policy does not show as a member of that policy in the Windows Update for Business deployment service, and so shows as "Not in any driver update policy" in the [firmware approval report](../WUfB-FirmwareApprovalReport/README.md).

## Checks, in order

1. **Intune record:** Entra device ID, last check-in, join type.
2. **Entra device object** and its group memberships, direct and nested.
3. **Intune driver update policy:** exists, its assignments, and whether the device is in an assigned group.
4. **Deployment service policy:** the policy with the same ID exists, its audience, and whether the device is a member.
5. **Deployment service registration:** the device's updatable asset, driver enrolment and any errors.

## Usage

```powershell
Install-Module Microsoft.Graph.Authentication -Scope CurrentUser
.\Test-WUfBDriverPolicyDevice.ps1 -DeviceName PC-001 -PolicyId 00000000-0000-0000-0000-000000000000
```

| Parameter | Required | Purpose |
|---|---|---|
| `-DeviceName` | Yes | Exact Intune device name |
| `-PolicyId` | Yes | ID of the Intune driver update policy (from the policy URL in the Intune admin centre) |

## Permissions

Read-only, delegated. Same scopes as the firmware approval report: `DeviceManagementManagedDevices.Read.All`, `DeviceManagementConfiguration.Read.All`, `Group.Read.All`, `Device.Read.All`.

Console output only. Nothing is written to disk.

---
<!-- nav:end -->
[Back to BIOS and Firmware](../README.md) | [Back to the full index](../../README.md)
