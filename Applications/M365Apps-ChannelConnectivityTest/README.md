<!-- nav:top -->
[Home](../../README.md) / [Applications](../README.md) / **M365 Apps Channel Connectivity Test**

# M365 Apps Channel Connectivity Test

<!-- glance:start -->
> Checks a device can reach the Monthly Enterprise Channel CDN: channel, proxy, DNS, TCP and HTTP.

| | |
|---|---|
| **Type** | Device script |
| **Runs on** | Device (SYSTEM) |
| **Scripts** | [`Test-M365MonthlyEnterpriseChannel.ps1`](Test-M365MonthlyEnterpriseChannel.ps1) |
<!-- glance:end -->

`Test-M365MonthlyEnterpriseChannel.ps1` checks whether a device can reach the Microsoft 365 Apps Monthly Enterprise Channel update source.

1. Reports the Click-to-Run channel (`CDNBaseUrl`, `UpdateChannel`, `UpdateUrl`) and any `officeupdate` policy. Flags `UpdateUrl` because it overrides the CDN.
2. Shows the WinHTTP proxy, which the SYSTEM-run Click-to-Run service uses.
3. DNS and TCP (3-second timeout) checks for the Office CDN and config endpoints. CDN hosts are critical, config hosts are warnings.
4. HTTP HEAD on `Office/Data/v64.cab` and `v32.cab` on the channel CDN path.

Exit 0 if all critical checks pass, 1 otherwise, so it works as a detection script.

```powershell
.\Test-M365MonthlyEnterpriseChannel.ps1 -LogPath C:\Temp\MEC.csv
```
Run as SYSTEM (`psexec -s -i powershell.exe` or Intune) for a result that matches the update service.

See also [M365 Apps Security Update](../M365Apps-SecurityUpdate/README.md), which forces a security build once the device can reach the CDN.

---
<!-- nav:end -->
[Back to Applications](../README.md) | [Back to the full index](../../README.md)
