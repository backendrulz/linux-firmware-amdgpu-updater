# AMDGPU Firmware Updater for Linux

A lightweight Bash script to automatically download and install the latest AMD graphics (`amdgpu`) firmware directly from the official [`linux-firmware.git`](https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git) repository.

## Features
- **Efficient & Fast:** Uses `git sparse-checkout` to only download the `amdgpu` folder and supports incremental updates.
- **Automated:** Installs the binaries and rebuilds `initramfs` automatically.
- **Safe:** Aborts immediately if any command fails.

## Prerequisites

- **Compatibility:** ONLY compatible with **Ubuntu-based distributions** (Ubuntu, Linux Mint, Pop!_OS, etc.) because it relies on `update-initramfs`.
- **Required package:** `git`

## Usage

1. Clone or download the script.
2. Make it executable:
   ```bash
   chmod +x update-amdgpu-firmware.sh
   ```
3. Run the script:
   ```bash
   ./update-amdgpu-firmware.sh
   ```

## How It Works

1. Creates a working directory at `/tmp/amdgpu_firmware_update`.
2. Uses Git sparse-checkout to pull *only* the `amdgpu/*` directory from `git.kernel.org` (or updates an existing pull).
3. Copies all downloaded `.bin` files to your system's `/lib/firmware/amdgpu/` directory (requires `sudo`).
4. Runs `sudo update-initramfs -u` to apply the new firmware to your boot image.
5. Asks if you want to keep the temporary downloaded files for faster future updates.

## Important Note

Obtaining firmware directly from the upstream development repository provides the absolute latest fixes, but *might* occasionally introduce instability compared to your distribution's stable packages. Use at your own risk.

## License

Provided as-is. The AMDGPU firmware itself is subject to the licensing terms in the linux-firmware repository.
