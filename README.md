# vmware-secure-boot
Signs VMware `vmnet` and `vmmon` kernel modules with generated secure boot keys to allow VMware Workstation to work on Secure Boot-enabled Linux systems. Currently only known to work on Fedora Linux 43 - it may work on other distros, but has not yet been tested.

### Description
Commands used in this script are based on [Broadcom's documentation](https://knowledge.broadcom.com/external/article?legacyId=2146460) on an issue that can occur with VMware Workstation on Secure Boot-enabled Linux systems. Fresh installations of Workstation on these systems (and existing installations following a Linux kernel update) may fail to start VMs with errors related to the `vmnet` and `vmmon` kernel modules not being loaded. These errors occur because Secure Boot does not allow loading of unsigned kernel modules, so `vmnet` and `vmmon` must be signed on installation of VMware and re-signed for each kernel update.

### Disclaimer
This script has only been tested on Fedora Linux 43 using kernel version 6.17.12 and an existing installation of VMware Workstation following a kernel update. Commands from Broadcom's documentation were modified for this script due to the location of some required files being different on my system. It *should* work on any Fedora system (and may work on other distros), but I haven't tested it extensively yet. This documentation will be updated once that changes.

### Issues
Please open an issue if any problems occur! Letting me know when issues occur is how I can make this script better for everyone.
