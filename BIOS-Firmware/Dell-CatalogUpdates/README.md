<!-- nav:top -->
[Home](../../README.md) / [BIOS and Firmware](../README.md) / **Dell Catalogue Update Detection**

# Dell Catalogue Update Detection

<!-- glance:start -->
> Finds missing Dell BIOS and driver updates from Dell's catalogue XML, without Dell Command | Update.

| | |
|---|---|
| **Type** | Win32 app + Detection |
| **Runs on** | Device (SYSTEM) |
| **Scripts** | [`Detect-DellUpdates-Catalog.ps1`](Detect-DellUpdates-Catalog.ps1), [`Install-DellCatalog.ps1`](Install-DellCatalog.ps1) |
<!-- glance:end -->

Finds missing Dell BIOS and driver updates on a device **without Dell Command | Update**, by comparing what is installed against Dell's own catalogue XML for that model.

## Files

| File | Role |
|---|---|
| `Install-DellCatalog.ps1` | Win32 app. Copies the catalogue XML for this device's System ID into `C:\ProgramData\DellCatalogs` and records the package version in `HKLM\SOFTWARE\DellCatalogs`. |
| `Detect-DellUpdates-Catalog.ps1` | Intune Remediations detection script. Compares the installed BIOS and PCI / HD Audio drivers with the newest versions in the catalogue. Read-only. |

## How it works

1. **Package the catalogues.** Put the extracted Dell catalogue XML files in a `Catalogs` folder next to `Install-DellCatalog.ps1` (any subfolders, named `<Model>_<SystemID>.xml`). Wrap the folder as a `.intunewin`.
2. **Deploy the catalogue app.** On each device only the catalogue matching its System ID (`Win32_ComputerSystem.SystemSKUNumber`) is copied, about 10 MB rather than the whole set.
3. **Run the detection.** The detection script finds the device's catalogue and compares:
   - **BIOS:** installed version against the newest BIOS in the catalogue.
   - **Drivers:** each installed PCI and HD Audio driver against the newest catalogue driver for the same hardware ID.
4. The result appears in the Remediations report. An HTML report of every comparison is written to the IME Logs folder.

## Install-DellCatalog.ps1

```powershell
# Install
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Install-DellCatalog.ps1
# Uninstall
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Install-DellCatalog.ps1 -Uninstall
```

| Parameter / setting | Default | Purpose |
|---|---|---|
| `-Destination` | `C:\ProgramData\DellCatalogs` | Where the catalogue is copied |
| `-Uninstall` | Off | Removes the catalogue and registry record |
| `$PackageVersion` | Date string | Bump on every package rebuild, and use it in the app's registry detection rule |

Detection rule for the app: registry `HKLM\SOFTWARE\DellCatalogs`, value `PackageVersion` equals the `$PackageVersion` in the script. The key also records the System ID, model, catalogue file, catalogue version and date, and install time.

## Detect-DellUpdates-Catalog.ps1

| Parameter / setting | Default | Purpose |
|---|---|---|
| `-CatalogRoot` | `C:\ProgramData\DellCatalogs` | Local folder or UNC path holding the catalogues |
| `$CheckDrivers` | `$true` | `$false` checks the BIOS only |
| `$MaxCatalogAgeDays` | `14` | Warns when the catalogue is older than this |

| Exit code | Meaning |
|---|---|
| 0 | Up to date, or not a Dell |
| 1 | Updates available, or the check could not run |

Run as SYSTEM in 64-bit PowerShell, detection only (no remediation script).

## Logs

In `%ProgramData%\Microsoft\IntuneManagementExtension\Logs`: `DellCatalog-Install.log`, `DellCatalog-Detection.log` and `DellCatalog-Report.html`.

---
<!-- nav:end -->
[Back to BIOS and Firmware](../README.md) | [Back to the full index](../../README.md)
