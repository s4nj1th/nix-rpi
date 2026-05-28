<div align="center">
    <img src="assets/logo.png" width="384" />
    <h1>nix-rpi</h1>
    <p>Minimal flake-based NixOS scaffold for a Raspberry Pi image.</p>
</div>

## Project Structure

- `flake.nix` - Main Nix flake file that defines outputs and nixpkgs inputs.
- `configuration.nix` - Top-level NixOS configuration entry point.
- `hosts/rpi4.nix` - Raspberry Pi 4 hardware-specific settings.
- `modules/default.nix` - Aggregator for modular NixOS modules.
- `modules/boot.nix` - Kernel and boot loader configuration.
- `modules/networking.nix` - Network manager setup.
- `modules/services.nix` - SSH and other system services.
- `modules/security.nix` - User accounts, sudo, and security settings.
- `modules/packages.nix` - System-wide package declarations.
- `overlays/` - Custom package overrides (empty by default).
- `packages/` - Custom Nix derivations (empty by default).

## Prerequisites

### Build Machine Requirements

You need **NixOS** or **Linux with Nix installed** to build the SD image. macOS with Nix is also supported but requires ARM emulation setup.

#### On NixOS or Linux:

- Nix package manager installed
- `nix-command` and `flakes` experimental features enabled

#### On macOS:

Enable ARM emulation in your Nix configuration:

```nix
# In /etc/nix/nix.conf or ~/.config/nix/nix.conf
extra-platforms = aarch64-linux arm-linux
```

Then rebuild and restart the Nix daemon.

### Hardware Requirements

- **Raspberry Pi 4** (2GB RAM minimum, 4GB+ recommended)
- **microSD card** (16GB minimum, 32GB+ recommended for headroom)
- **USB microSD card reader** for flashing the image
- **5V 3A USB-C power supply** for Raspberry Pi 4
- **HDMI cable** (for initial setup) or **Ethernet cable** (for headless setup)

## Building the SD Image

### Step 1: Clone or initialize the project

```bash
cd /path/to/nix-rpi
```

If starting from scratch:

```bash
git init
git add .
git commit -m "Initial nix-rpi scaffold"
```

### Step 2: Enable Nix flakes (if needed)

```bash
mkdir -p ~/.config/nix
echo "experimental-features = nix-command flakes" >> ~/.config/nix/nix.conf
```

Then reload the Nix daemon:

```bash
sudo systemctl restart nix-daemon
# Or on macOS:
launchctl stop org.nixos.nix-daemon
launchctl start org.nixos.nix-daemon
```

### Step 3: Build the SD image

This command builds the full aarch64 NixOS SD card image:

```bash
nix build '.#packages.aarch64-linux.sd-image' --cores 4 -j 2
```

**Explanation of flags:**

- `.#packages.aarch64-linux.sd-image` - Build the SD image output from the flake.
- `--cores 4` - Use up to 4 CPU cores per derivation (adjust to your system).
- `-j 2` - Build up to 2 derivations in parallel.

**Build time:** 15–45 minutes depending on:

- CPU cores on your build machine
- Available binary cache hits
- Whether you're cross-compiling (x86_64 → aarch64)

### Step 4: Locate the built image

After a successful build, the image is in:

```bash
result/sd-image/nix-rpi.img
```

Verify the image exists and has a reasonable size (usually 500MB–2GB uncompressed):

```bash
ls -lh result/sd-image/
```

## Flashing the SD Card to Hardware

### Option A: Using `dd` (Linux/macOS, command-line)

> **⚠️ WARNING:** The `dd` command is destructive. Double-check the device name to avoid overwriting your system disk!

**Step 1: Identify your SD card device**

On Linux:

```bash
lsblk
# Look for a device like /dev/sda, /dev/sdb, /dev/sdc (not a partition like /dev/sda1)
```

On macOS:

```bash
diskutil list
# Look for a device like /dev/disk2 (not /dev/disk2s1)
```

**Step 2: Unmount the SD card (if auto-mounted)**

On Linux:

```bash
sudo umount /media/user/SD_CARD_NAME  # or wherever it mounted
```

On macOS:

```bash
diskutil unmountDisk /dev/disk2  # Replace disk2 with your device
```

**Step 3: Flash the image**

On Linux:

```bash
sudo dd if=result/sd-image/nix-rpi.img of=/dev/sdX bs=4096 conv=fsync status=progress
# Replace /dev/sdX with your actual SD card (e.g., /dev/sdb, /dev/sdc)
```

On macOS:

```bash
sudo dd if=result/sd-image/nix-rpi.img of=/dev/rdiskX bs=4096 conv=fsync status=progress
# Use /dev/rdiskX (with 'r') for faster writes; replace X with your disk number
```

**Step 4: Verify and eject**

On Linux:

```bash
sudo eject /dev/sdX
```

On macOS:

```bash
diskutil eject /dev/disk2
```

### Option B: Using `balenaEtcher` (GUI, all platforms)

1. Download [balenaEtcher](https://www.balena.io/etcher/)
2. Open balenaEtcher
3. Click **Select Image** → choose `result/sd-image/nix-rpi.img`
4. Click **Select Target** → choose your SD card
5. Click **Flash**
6. Wait for completion and verification
7. Eject the SD card

### Option C: Using `Raspberry Pi Imager` (GUI, official tool)

1. Download [Raspberry Pi Imager](https://www.raspberrypi.com/software/)
2. Open the application
3. Click **Choose Device** → select your Raspberry Pi model (Pi 4 or Pi 5)
4. Click **Choose OS** → scroll to **Use custom** and select the image file
5. Click **Choose Storage** → select your SD card
6. Click **Next** → confirm and flash
7. Wait for completion

## First Boot on Raspberry Pi Hardware

### Step 1: Insert SD card and power on

1. Remove the SD card from your build machine
2. Insert the SD card into the Raspberry Pi's microSD slot
3. Connect the Raspberry Pi to power via USB-C

The system will boot in 30–60 seconds.

### Step 2: Initial login

**With HDMI/keyboard (graphical console):**

- Monitor will display the NixOS boot messages and login prompt
- Username: `nix-rpi`
- Password: `changeme`

**Via SSH (headless, recommended):**

- Connect Ethernet cable to the Pi (or configure WiFi first)
- On your build machine, find the Pi's IP address:
    ```bash
    ping nix-rpi.local
    # Or use your router's DHCP client list
    ```
- SSH into the Pi:
    ```bash
    ssh nix-rpi@nix-rpi.local
    # Or use the IP address directly
    ssh nix-rpi@192.168.1.XXX
    ```
- Enter password: `changeme`

### Step 3: Change the default password immediately

```bash
passwd
# Follow the prompts to enter a new password
```

### Step 4: (Recommended) Configure SSH key authentication

On your build machine, copy your public SSH key to the Pi:

```bash
ssh-copy-id nix-rpi@nix-rpi.local
```

Then test passwordless login:

```bash
ssh nix-rpi@nix-rpi.local
```

On the Pi, disable password authentication in `/etc/ssh/sshd_config` and rebuild:

```bash
# Edit the sshd_config in the NixOS module:
# Edit modules/services.nix and set:
#   services.openssh.settings.PasswordAuthentication = false;
# Then rebuild:
sudo nixos-rebuild switch --flake /etc/nixos#nix-rpi
```

## Post-Installation Customization

### Accessing the configuration on the Pi

The NixOS configuration is copied to the Pi at `/etc/nixos/configuration.nix`:

```bash
ssh nix-rpi@nix-rpi.local
cat /etc/nixos/configuration.nix
```

### Rebuilding the system

After modifying the Nix configuration, rebuild on the Pi:

```bash
ssh nix-rpi@nix-rpi.local
sudo nixos-rebuild switch --flake /etc/nixos
```

Or from your build machine, push changes and rebuild remotely using `nixos-rebuild --target-host`:

```bash
nix flake update  # Update inputs if needed
nixos-rebuild switch --target-host nix-rpi@nix-rpi.local --flake '.#nix-rpi'
```

### Adding packages and services

Edit the modules and rebuild:

1. **System packages:** Edit `modules/packages.nix`
2. **Services:** Edit or add files in `modules/`
3. **User config:** Edit `modules/security.nix`

Example: Add `golang` to system packages

```nix
# In modules/packages.nix
environment.systemPackages = with pkgs; [
  cargo
  git
  golang  # <-- Added
  htop
  python3
  rustc
  tmux
  vim
  wget
];
```

Then rebuild on the Pi:

```bash
sudo nixos-rebuild switch --flake /etc/nixos
```

## Troubleshooting

### The SD image build fails

- **Check disk space:** `df -h` (need at least 10GB free)
- **Check Nix cache:** `nix store verify --all`
- **Enable verbose output:** Add `--verbose` to the build command

### The Pi won't boot

- **Verify the image was fully written:** `sudo dd if=/dev/sdX bs=4096 count=1 | xxd | head`
- **Try a different microSD card** (some older cards have compatibility issues)
- **Check power supply:** Use an official 5V 3A USB-C supply

### Can't SSH into the Pi

- **Verify network connectivity:** Ping the Pi first
- **Check firewall:** SSH is enabled by default; ensure no firewall is blocking port 22
- **Restart SSH service:** Log in via HDMI and run `sudo systemctl restart sshd`

### Slow builds on macOS

- Nix on macOS uses QEMU for aarch64 emulation, which is slower than native builds
- Consider using a Linux build machine or leveraging binary caches

## Advanced Customization

### Supporting Raspberry Pi 5

Create `hosts/rpi5.nix` with Pi 5–specific settings, then add it to `configuration.nix`.

### Adding Home Manager

Edit `flake.nix` to include Home Manager and configure user-level packages and dotfiles.

### Encrypted Secrets

Use `agenix` or `sops-nix` to encrypt SSH keys and API credentials in the repo.

### Custom Overlays

Add package overrides in `overlays/` and wire them into `flake.nix`.

## Further Resources

- [NixOS Manual](https://nixos.org/manual/nixos/stable/)
- [NixOS Wiki: Raspberry Pi](https://nixos.wiki/wiki/NixOS_on_ARM/Raspberry_Pi)
- [Nix Flakes](https://nixos.wiki/wiki/Flakes)
- [mattbun's NixOS RPi Guide](https://mattbun.io/posts/building-nixos-rpi-images/)

## License

This project is licensed under the GNU AGPLv3. See the [LICENSE](./LICENSE) file for details.
