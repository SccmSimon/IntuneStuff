<!-- nav:top -->
[Home](../../README.md) / [Intune](../README.md) / **No-op Remediation**

# No-op Remediation

<!-- glance:start -->
> Do-nothing pair for testing the Remediations pipeline end to end.

| | |
|---|---|
| **Type** | Remediation |
| **Runs on** | Device (SYSTEM) |
| **Scripts** | [`Detect-NoOp.ps1`](Detect-NoOp.ps1), [`Remediate-NoOp.ps1`](Remediate-NoOp.ps1) |
<!-- glance:end -->

| Script | Role |
|---|---|
| `Detect-NoOp.ps1` | Always exits 0 (compliant) |
| `Remediate-NoOp.ps1` | Does nothing, exits 0 |

## Uses
- Confirm the Remediations pipeline works on a device or group (licensing, IME health, check-in timing).
- Hold a placeholder assignment while the real logic is built.
- Test reporting and schedules with no risk to endpoints.

To exercise the remediation path, change detection to `exit 1`. Output then appears in both report columns. If you see "No-op remediation: no action taken" from a different package, that is Intune's own message meaning detection returned compliant and remediation never ran.

---
<!-- nav:end -->
[Back to Intune](../README.md) | [Back to the full index](../../README.md)
