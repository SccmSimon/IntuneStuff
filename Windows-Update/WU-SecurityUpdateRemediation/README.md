<!-- nav:top -->
[Home](../../README.md) / [Windows Update](../README.md) / **Windows Security Update Remediation**

# Windows Security Update Remediation

<!-- glance:start -->
> Installs missing Critical and Important security updates to meet the Cyber Essentials 14-day rule. Process guide included.

| | |
|---|---|
| **Type** | Docs (scripts to follow) |
| **Runs on** | Device (SYSTEM) |
| **Guide** | [WU SecurityUpdateRemediation Guide](docs/WU-SecurityUpdateRemediation-Guide.md) |
<!-- glance:end -->

> **Scripts coming soon.** This folder holds the process guide. The two scripts it describes, `WURemediation-Detection.ps1` and `WURemediation-Remediation.ps1` (v1.5), will be added here.

An Intune Remediation that makes sure every Windows device installs missing Critical and Important security updates, so the estate meets the Cyber Essentials 14-day patching rule.

Full guide: [Windows Security Update Remediation: Process & Implementation Guide](docs/WU-SecurityUpdateRemediation-Guide.md) (also as [Word](docs/WU-SecurityUpdateRemediation-Guide.docx)).

## Summary

| Script | Purpose | Exit codes |
|---|---|---|
| `WURemediation-Detection.ps1` | Checks for missing in-scope updates, disabled services and blockers. Makes no changes. | 0 = compliant, 1 = run remediation |
| `WURemediation-Remediation.ps1` | Removes blockers, repairs services, installs missing in-scope updates. Never restarts the device. | 0 = success, 1 = one or more failures |

**In scope:** Security Updates rated Critical or Important (unrated treated as Critical), including hidden ones, for Microsoft products delivered through Microsoft Update.
**Out of scope:** optional and preview updates, Moderate and Low, drivers and firmware, feature updates, Defender definitions and third-party software.

## How remediation works

1. Stops the ConfigMgr client (co-managed devices only).
2. Backs up the Windows Update policy keys.
3. Removes blocking values set by GPO, ConfigMgr, Intune or a user pause.
4. Repairs the update services and registers Microsoft Update.
5. Scans Microsoft Update directly and installs in-scope updates one at a time, within a 20-minute budget.
6. Scans again, then restarts the ConfigMgr client and triggers its update scan.

Policies reapply at their next refresh. That is expected: the package closes the compliance gap, it does not replace normal patching. Feature update settings such as `TargetReleaseVersion` are never touched.

## Intune settings

| Setting | Value |
|---|---|
| Run using logged-on credentials | No (SYSTEM) |
| Run in 64-bit PowerShell | Yes |
| Schedule | Daily (hourly for a backlog), pilot group first |

---
<!-- nav:end -->
[Back to Windows Update](../README.md) | [Back to the full index](../../README.md)
