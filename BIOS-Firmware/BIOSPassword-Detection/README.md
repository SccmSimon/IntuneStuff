<!-- nav:top -->
[Home](../../README.md) / [BIOS and Firmware](../README.md) / **BIOS Password Detection**

# BIOS Password Detection

<!-- glance:start -->
> Reports whether a BIOS admin or power-on password is set on Dell and HP devices, with no vendor tools needed.

| | |
|---|---|
| **Type** | Detection |
| **Runs on** | Device (SYSTEM) |
| **Scripts** | [`Detect-BIOSPassword.ps1`](Detect-BIOSPassword.ps1) |
<!-- glance:end -->

`Detect-BIOSPassword.ps1` reports whether a BIOS admin (setup) or system (power-on) password is set on a Dell or HP device. A BIOS admin password is a common reason BIOS capsule updates fail to apply.

It reads the BIOS management interface built into the firmware, so it needs no Dell Command | Update, Dell Command | Monitor or HP CMSL. Read-only.

## How it reads the state

| Vendor | Source, in order |
|---|---|
| Dell | Dell BIOS WMI (`root/dcim/sysman/wmisecurity`, most business models from about 2018), then Dell Command \| Monitor if it happens to be installed |
| HP | HP BIOS WMI built into the firmware (`root/HP/InstrumentedBIOS`) |
| Other | Reported as not supported |

## Output and exit codes

One line in the Intune report:

```text
Vendor | Admin/Setup password | System/Power-on password | Source
```

| Exit code | Meaning | Intune report |
|---|---|---|
| 0 | No BIOS password | Without issues |
| 1 | Password set, or state unknown | With issues |

## Intune settings

Use as the detection script of an Intune Remediation with no remediation script. Run as SYSTEM in 64-bit PowerShell.

Log: `%ProgramData%\Microsoft\IntuneManagementExtension\Logs\BIOSPassword-Detection.log`

---
<!-- nav:end -->
[Back to BIOS and Firmware](../README.md) | [Back to the full index](../../README.md)
