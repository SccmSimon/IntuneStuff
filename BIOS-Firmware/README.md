[Home](../README.md) / **BIOS and Firmware**

# BIOS and Firmware

Dell and HP BIOS updates through Win32 apps, Windows Update and driver update policies, plus the tools to find out why a BIOS did not apply.

| Solution | Type | What it does |
|---|---|---|
| [WUfB Firmware Approval Report](WUfB-FirmwareApprovalReport/README.md) | Admin script + GUI tool | Which devices have no approved BIOS in their Intune driver update policy, and why. CSV report and WPF front end. |
| [BIOS Updates from Windows Update](WindowsUpdate-BIOSRemediation/README.md) | Remediation | Installs Dell and HP BIOS updates from Microsoft Update and restages packages that installed but never applied. |
| [Dell BIOS Update](Dell-BIOSUpdate-Win32App/README.md) | Win32 app | Win32 app that stages the latest Dell BIOS with Dell Command \| Update. No models or versions hard coded. |
| [HP BIOS Update](HP-BIOSUpdate-Win32App/README.md) | Win32 app | Win32 app that stages the latest HP BIOS with HP CMSL. No models or versions hard coded. |
| [HP BIOS Update (Remediation)](HP-BIOSUpdate-Remediation/README.md) | Remediation | Targeted HP CMSL BIOS update for chosen models, as an Intune remediation script. |
| [Dell Catalogue Update Detection](Dell-CatalogUpdates/README.md) | Win32 app + Detection | Finds missing Dell BIOS and driver updates from Dell's catalogue XML, without Dell Command \| Update. |
| [Windows Update Firmware Status](WUFirmwareStatus-Detection/README.md) | Detection | Reports whether Windows Update delivered the BIOS, and why not if it failed or is stuck. |
| [WUfB Driver Policy Device Test](WUfB-DriverPolicyDeviceTest/README.md) | Admin script | Diagnoses why a device assigned to a driver update policy is not a member of it in the WUfB deployment service. |
| [BIOS Password Detection](BIOSPassword-Detection/README.md) | Detection | Reports whether a BIOS admin or power-on password is set on Dell and HP devices, with no vendor tools needed. |
| [Firmware Update Diagnostics](FirmwareUpdate-Diagnostics/README.md) | Detection | Collects capsule, ESRT, BitLocker, power and BIOS settings so failing and working devices can be compared. |
| [Reset Staged BIOS](Reset-StagedBIOS/README.md) | Device script | Clears a BIOS package that installed but never applied, so it can be restaged or offered again. |

---
[Back to the full index](../README.md)
