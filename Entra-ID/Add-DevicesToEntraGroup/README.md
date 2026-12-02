<!-- nav:top -->
[Home](../../README.md) / [Entra ID](../README.md) / **Entra Device Group Tool**

# Entra Device Group Tool

<!-- glance:start -->
> Adds devices to an Entra ID group in bulk, with a dry run and colour-coded results.

| | |
|---|---|
| **Type** | GUI tool |
| **Runs on** | Admin workstation |
| **Scripts** | [`Add-DevicesToEntraGroup.ps1`](Add-DevicesToEntraGroup.ps1) |
<!-- glance:end -->

`Add-DevicesToEntraGroup.ps1` (v1.2) is a WPF tool that adds devices to an Entra ID security group in bulk, with a dry run first and colour-coded results.

## How to use it

1. Start the tool. It relaunches itself in STA mode if needed.
2. **Connect** to Microsoft Graph (interactive or device code sign-in).
3. Search for the target group by name, or paste its object ID, and select it.
4. Paste device names, FQDNs or Entra device IDs, or import them from CSV, TXT or XLSX. FQDNs are trimmed and duplicates removed.
5. Run a **dry run** (resolve only), check the results, then run it for real.
6. Filter the results and export them to CSV.

```powershell
.\Add-DevicesToEntraGroup.ps1
.\Add-DevicesToEntraGroup.ps1 -TenantId contoso.onmicrosoft.com
.\Add-DevicesToEntraGroup.ps1 -TenantId contoso.onmicrosoft.com -ClientId 00000000-0000-0000-0000-000000000000
```

| Parameter | Purpose |
|---|---|
| `-TenantId` | Optional tenant ID or domain. Can also be typed in the window. |
| `-ClientId` | Optional app registration to sign in with instead of "Microsoft Graph Command Line Tools", for tenants that block that app. Turns off WAM and uses browser sign-in. |

## Requirements

- Windows PowerShell 5.1 or PowerShell 7 on Windows
- `Microsoft.Graph.Authentication` only. It calls Graph with `Invoke-MgGraphRequest`, so there are no version clashes with the larger Graph SDK modules.

## Permissions

| Scope (delegated) | Used for |
|---|---|
| `Group.Read.All` | Finding the group |
| `Device.Read.All` | Resolving device names to Entra objects |
| `GroupMember.ReadWrite.All` | Adding members |

The signed-in account also needs a role that can manage the group (for example Groups Administrator or Intune Administrator), or must be an owner of the group.

## Notes

- This is the one tool in the collection that **writes** to your tenant. Always run the dry run first.
- Result statuses: Added, WouldAdd (dry run), AlreadyMember, NotFound, Duplicate (more than one Entra object with that name), DuplicateInput and Failed.

---
<!-- nav:end -->
[Back to Entra ID](../README.md) | [Back to the full index](../../README.md)
