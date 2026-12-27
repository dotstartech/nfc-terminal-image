# NFC Terminal Image - Raspberry Pi CM4

Custom Linux image built with Buildroot for Raspberry Pi Compute Module 4, carrier board [dotstartech/wall-panel](https://github.com/dotstartech/wall-panel) and [4 inch MIPI DSI LCD panel with ST7703 controller](https://github.com/dotstartech/st7703-gx040hd-driver)

<p>
  <img src="docs/nfc-lvgl-app-1.png" width="200" />
  <img src="docs/nfc-lvgl-app-2.png" width="200" />
  <img src="docs/nfc-lvgl-app-3.png" width="200" />
  <img src="docs/nfc-lvgl-app-4.png" width="200" />
  <img src="docs/nfc-lvgl-app-5.png" width="200" />
  <img src="docs/nfc-lvgl-app-6.png" width="200" />
  <img src="docs/nfc-lvgl-app-7.png" width="200" />
</p>

## Demo

https://github.com/user-attachments/assets/87c0f37a-04db-4ac4-80f2-3ddab294f5bf.webm

## Target Hardware

- **Board**: Raspberry Pi Compute Module 4 (**RAM**: 1GB, **Storage**: 8GB eMMC, **WiFi**: optional, **BT**: disabled)
- **Carrier**: [dotstartech/wall-panel](https://github.com/dotstartech/wall-panel) (rev 5 or later)
- **Display**: GX040HD-30MB-A1 (720x720 IPS LCD with ST7703 controller)
- **Backlight**: TI LM3630A (I2C0 @ 0x36)
- **Touch**: FocalTech FT6336U (I2C0 @ 0x48)
- **NFC**: NXP PN7160 (I2C1 @ 0x28)
- **RTC**: DS3231 (I2C1 @ 0x68)
- **Microphone**: Adafruit I2S MEMS SPH0645LM4H

> **Note**: The default configuration targets carrier rev 5 or later (LM3630A backlight) with a PN7160. Earlier carrier revisions (PWM backlight) are not supported out of the box, and PN7150-based boards are no longer supported.

## Features

- Linux Kernel 6.12 (Raspberry Pi fork)
- [ST7703 display panel driver](https://github.com/dotstartech/st7703-gx040hd-driver)
- LM3630A I2C backlight with perceptually uniform brightness steps
- FT6336U touchscreen support
- PN7160 NFC (NCI 2.0) with kernel driver (nxpnfc) and libnfc-nci
- DS3231 RTC support
- I2S MEMS microphone support (Adafruit SPH0645LM4H)
- RAUC OTA updates with A/B rootfs partition scheme
- I2C interface enabled (I2C0 and I2C1)
- USB Ethernet (smsc95xx for PoE backplate)
- WiFi on CM4 variants with on-board wireless (brcmfmac, wpa_supplicant)

## Directory Structure

```
nfc-terminal-image/
├── buildroot/                 # Buildroot source (separate clone, not tracked, 2026.02.x)
├── board/nfc-terminal/        # Board-specific files
│   ├── config.txt             # Raspberry Pi boot configuration
│   ├── cmdline.txt            # Kernel command line
│   ├── genimage.cfg           # Disk image layout (A/B partitions)
│   ├── linux.config.fragment  # Kernel config additions
│   ├── logo.png           # Boot splash image
│   ├── nfc-diag.sh            # NFC diagnostics script
│   ├── overlays/              # Device tree overlays
│   │   └── nfc-pn7160.dts     # NFC PN7160 overlay
│   ├── rauc/                  # RAUC OTA update configuration
│   │   ├── system.conf        # RAUC system config (slots, bootloader)
│   │   ├── rauc-boot-handler  # Custom A/B bootloader backend script
│   │   ├── certgen.sh         # Development certificate generator
│   │   └── certs/             # Signing certificates (dev only)
│   ├── post-build.sh          # Post-build rootfs customization
│   └── post-image.sh          # Image generation script
├── configs/                   # Buildroot defconfigs
│   └── nfc_terminal_cm4_defconfig
├── docs/                      # Reference documentation
│   ├── AN13287.pdf            # NXP PN7160 Linux porting guide
│   └── MQTT-TLS-IMPLEMENTATION.md # MQTT over TLS implementation notes
├── external/                  # Buildroot external tree hooks
├── package/                   # Custom Buildroot packages
│   ├── libnfc-nci/            # NFC userspace library (NXP NCI2.0-R1.1, patched)
│   ├── nfc-lvgl-app/          # LVGL touchscreen UI application
│   │   ├── src/               # Application source (C, LVGL, fonts)
│   │   ├── images/            # UI image assets
│   │   └── nfc-console        # Init wrapper script
│   ├── nxpnfc/                # PN7160 NFC kernel driver (out-of-tree)
│   └── st7703-gx040hd/        # ST7703 panel and LM3630A backlight driver package
├── patches/                   # Buildroot package patches
│   └── buildroot/
│       └── 0001-paho-mqtt-c-enable-MQTT5.patch
├── .github/
│   ├── instructions/          # Copilot agent instructions
│   └── workflows/build.yml    # CI build workflow
├── build.sh                   # Main build script
├── external.desc              # External tree descriptor
├── external.mk                # External tree makefile
├── Config.in                  # External tree Kconfig
├── LICENSE                    # Project license
└── README.md                  # This file
```

## Building Image

Install build dependencies (Debian/Ubuntu):

```bash
sudo apt-get update
sudo apt-get install -y build-essential git wget cpio unzip rsync bc \
    libncurses-dev libssl-dev python3 python3-dev python3-setuptools file
```

1. **Clone Buildroot**:

```bash
git clone https://github.com/buildroot/buildroot.git --branch 2026.02.x --depth 1
```

2. **Build the image**:

```bash
./build.sh
```

This configures Buildroot with the external tree and builds everything.

3. **Build script commands**:

| Command | Description |
|---------|-------------|
| `./build.sh` | Build the complete image (default, without demo app) |
| `./build.sh build --demo-app` | Build the image with nfc-lvgl-app demo included |
| `./build.sh config` | Apply NFC Terminal defconfig without building |
| `./build.sh menuconfig` | Open Buildroot interactive configuration menu |
| `./build.sh linux-menuconfig` | Open Linux kernel configuration menu |
| `./build.sh savedefconfig` | Save current config back to defconfig file |
| `./build.sh clean` | Remove build artifacts (keeps config) |
| `./build.sh distclean` | Remove ALL build artifacts and configuration |
| `./build.sh rebuild-kernel` | Rebuild the Linux kernel and all out-of-tree modules |
| `./build.sh rebuild-driver` | Rebuild only the ST7703 display driver |
| `./build.sh rebuild-demoapp` | Rebuild the nfc-lvgl-app demo |
| `./build.sh flash /dev/sdX` | Flash built image to SD card or eMMC device |
| `./build.sh rpiboot` | Start rpiboot for CM4 eMMC programming mode |
| `./build.sh desktop-build` | Build nfc-lvgl-app for desktop (x86_64) with SDL2 for UI testing |
| `./build.sh dist [version]` | Create signed RAUC bundle + version file (reads `nfc-terminal.version` if no version given) |

4. **Output files** will be in `buildroot/output/images/`:
   - `nfc-terminal.img` - Complete bootable image
   - `Image` - Linux kernel
   - `rootfs.ext4` - Root filesystem
   - `bcm2711-rpi-cm4.dtb` - Device tree

## Flashing Image

1. Install boot jumpers on IO board to disable eMMC boot
2. Connect IO board USB to host
3. Flash using rpiboot:
```bash
sudo ./buildroot/output/host/bin/rpiboot

# Wait for eMMC to appear as mass storage, then:
# IMPORTANT: Unmount any auto-mounted partitions first!
sudo umount /dev/sdX1 /dev/sdX2 2>/dev/null || true
sudo dd if=buildroot/output/images/nfc-terminal.img of=/dev/sdX bs=4M status=progress
sync
```

> **Note**: The `./build.sh flash` command will automatically detect and offer to unmount any mounted partitions.

Alternatively Raspberry Pi Imager can be used to flash the image.

4. Disconnect IO board USB from host
5. Switch boot jumper back to eMMC boot
6. Connect LAN cable to PoE switch

## Testing with QEMU

The image can be tested in QEMU without real hardware for basic validation of boot and rootfs.

### Prerequisites

Install QEMU for ARM64:

```bash
# Debian/Ubuntu
sudo apt-get install qemu-system-arm

# Fedora
sudo dnf install qemu-system-aarch64
```

### Running

```bash
./qemu-run.sh
```

Press `Ctrl-A X` to exit QEMU.

### How It Works

QEMU doesn't have Raspberry Pi 4/CM4 machine emulation, so the script uses the generic ARM64 `virt` machine with a Cortex-A72 CPU. It performs direct kernel boot with the rootfs mounted as a virtio block device.

**What works in QEMU:**
- Kernel boot and init system
- Network via user-mode networking (SSH available on `localhost:2222`)
- Basic userspace and shell access

**What doesn't work (requires real hardware):**
- NFC (`/dev/nxpnfc` won't exist - nfc-console will timeout after 30s)
- Display (ST7703) and touch
- I2C, GPIO, and other Pi-specific peripherals

SSH into the QEMU instance:

```bash
ssh -p 2222 root@localhost
# Password: nfc-terminal
```

## Configuration

Key display, I2C, I2S and peripheral settings in `/boot/config.txt`:

```ini
# I2C
dtparam=i2c_arm=on    # I2C1 (GPIO 2/3) - RTC, NFC
dtparam=i2c_vc=on     # I2C0 (GPIO 0/1) - Touch controller, backlight

# I2S
dtparam=i2s=on

# Display (panel overlay with LM3630A I2C backlight)
dtoverlay=vc4-kms-v3d
dtoverlay=st7703-gx040hd-i2c
dtoverlay=ft6336u-gx040hd

# DS3231 RTC on I2C1
dtoverlay=i2c-rtc,ds3231

# PN7160 NFC on I2C1 with kernel driver
dtoverlay=nfc-pn7160

# SPH0645LM4H mic uses the Google VoiceHAT soundcard driver via I2S
dtoverlay=googlevoicehat-soundcard
```

### I2C Bus Usage

| Bus | Address | Device | Driver |
|-----|---------|--------|--------|
| I2C0 (i2c_vc) | 0x36 | LM3630A Backlight Driver | lm3630a-gx040hd |
| I2C0 (i2c_vc) | 0x48 | FT6336U Touch Controller | edt_ft5x06 |
| I2C1 (i2c_arm) | 0x28 | PN7160 NFC Controller | nxpnfc_i2c |
| I2C1 (i2c_arm) | 0x68 | DS3231 RTC | rtc-ds1307 |

- **I2C0** (GPIO 0/1): Reserved for DSI display peripherals (touch controller, backlight)
- **I2C1** (GPIO 2/3): General peripherals (RTC, NFC, user devices)

## NFC Architecture

The NFC subsystem uses NXP's PN7160 chip (NCI 2.0) interfaced via I2C, with kernel-level GPIO control as described in NXP's PN7160 Linux porting guide ([AN13287](docs/AN13287.pdf), section 4.1).

### Software Stack

```
┌─────────────────────────────────────────────┐
│    nfc-lvgl-app / nfcDemoApp (poll mode)    │  User Application
├─────────────────────────────────────────────┤
│          libnfc-nci (NCI2.0-R1.1)           │  NFC Middleware
│  (NXPNFCLinux/linux_libnfc-nci + patches)   │
├─────────────────────────────────────────────┤
│         /dev/nxpnfc (char device)           │  Device Node
├─────────────────────────────────────────────┤
│           nxpnfc_i2c.ko (kernel)            │  Kernel Driver
│      (GPIO control, I2C communication)      │
├─────────────────────────────────────────────┤
│    i2c1 @ 0x28    │    GPIO5 (IRQ)          │  Hardware
│                   │    GPIO6 (VEN)          │
│                   │    GPIO7 (DWL_REQ)      │
├───────────────────┴─────────────────────────┤
│              NXP PN7160 Chip                │
└─────────────────────────────────────────────┘
```

**Key design choice:** libnfc-nci talks to the chip through the kernel driver (`NXP_TRANSPORT=0x00` and `NXP_NFC_DEV_NODE="/dev/nxpnfc"` in `/etc/libnfc-nxp.conf`, both upstream defaults). The alternative userspace transport (`ALT_I2C`, GPIO control via sysfs, AN13287 section 4.2) is not used because the GPIO sysfs interface fails on modern kernels/CM4 for GPIOs managed by pinctrl. The kernel driver handles GPIO control internally, which is more reliable.

### nxpnfc Kernel Driver (Kernel 6.x Patches)

The I2C part of NXP's [nxpnfc](https://github.com/NXPNFCLinux/nxpnfc) driver is vendored in `package/nxpnfc/` and built out-of-tree as `nxpnfc_i2c.ko`. It required several modifications to compile on Linux kernel 6.x:

| Original Code | Fixed Code | Reason |
|---------------|------------|--------|
| `no_llseek` | `noop_llseek` | `no_llseek` removed in kernel 6.12 |
| `int nfc_i2c_dev_probe(struct i2c_client *client, const struct i2c_device_id *id)` | `int nfc_i2c_dev_probe(struct i2c_client *client)` | `i2c_device_id` parameter removed in 6.3+ |
| `int nfc_i2c_dev_remove(...)` | `void nfc_i2c_dev_remove(...)` | Return type changed to void in 6.1+ |
| `class_create(THIS_MODULE, classname)` | `class_create(classname)` | Module parameter removed in 6.4+ |

The vendored copy also fixes robustness issues of the upstream code:

- `poll()`/`select()` report the device readable only while the chip signals data on its IRQ line, so the 2 s read timeout of libnfc-nci takes effect and its reader thread no longer blocks in `read()` indefinitely
- `NFC_POWER_OFF` wakes up a blocked `read()`, which then returns an error instead of waiting for an interrupt that cannot come
- A failed probe releases all GPIOs and the IRQ, an unusable firmware download GPIO aborts the probe, and the device node is created only once the driver is fully set up
- Unbinding the driver while `/dev/nxpnfc` is open powers the chip down and makes all further I/O on the open file fail with `ENODEV`; the driver data is freed when the file is closed

The driver creates `/dev/nxpnfc`, the default device node of libnfc-nci NCI2.0, so no device node override is needed.

### libnfc-nci (NCI 2.0)

The userspace stack is NXP's [linux_libnfc-nci](https://github.com/NXPNFCLinux/linux_libnfc-nci) release `NCI2.0-R1.1`, built with the patches in `package/libnfc-nci/`:

| Patch | Purpose |
|-------|---------|
| `0001-fix-pointer-comparison-doReadT4tData` | Fix a pointer comparison that GCC 13+ rejects |
| `0003-use-etc-config-paths` | Read the configuration from `/etc` instead of `/usr/local/etc` and keep NFA storage and config state on `/data` |
| `0004-fix-split-npos-truncation` | Fix a 64-bit `std::string::npos` truncation that aborted the stack on byte-array config values |
| `0005-pn7160-nfa-proprietary-defaults` | Compile in NXP's PN7160 protocol/discovery mappings (the AOSP defaults make `RF_DISCOVER_CMD` fail with `SYNTAX_ERROR`) |
| `0006-persist-config-stamp-on-data` | Keep the applied-config stamp on `/data` instead of tmpfs, so the slow one-time config pass does not run on every boot |
| `0007-drop-b-prime-poll` | Never poll for B-prime, which the PN7160 rejects |
| `0008-reader-mode-skip-ee-routing` | Skip NFCEE AID registration and listen routing in reader mode, which block without a secure element |

At install time `libnfc-nci.mk` also tunes `/etc/libnfc-nci.conf` for a reader-only terminal: passive polling for NFC-A/B/F/V only (`POLLING_TECH_MASK=0x0F`), P2P and host listen disabled, and `NFA_PROPRIETARY_CFG` set to NXP's PN7160 values.

### Device Tree Overlay

The NFC overlay (`board/nfc-terminal/overlays/nfc-pn7160.dts`) configures:

```dts
nxpnfc@28 {
    compatible = "nxp,nxpnfc";          // Driver compatible string
    reg = <0x28>;                       // I2C address
    nxp,nxpnfc-irq = <&gpio 5 0>;       // GPIO5 for data-ready interrupt (IRQ)
    nxp,nxpnfc-ven = <&gpio 6 0>;       // GPIO6 for chip enable (VEN)
    nxp,nxpnfc-fw-dwnld = <&gpio 7 0>;  // GPIO7 for firmware download request (DWL_REQ)
};
```

GPIO pin functions:
- **GPIO5 (BCM)**: Interrupt (IRQ) - signals when NFC data is ready to read
- **GPIO6 (BCM)**: Enable (VEN) - powers on/off the NFC chip
- **GPIO7 (BCM)**: Firmware download request (DWL_REQ) - held low for normal NCI operation

### Autostart

BusyBox init starts the NFC application on the display console (`tty1::respawn:/usr/bin/nfc-console` in `/etc/inittab`) and restarts it whenever it exits. The `nfc-console` script:
1. Waits for the `/dev/nxpnfc` device node (up to 30 seconds)
2. Sets appropriate permissions on the device
3. Runs `nfc-lvgl-app` (image built with `--demo-app`) or `nfcDemoApp poll` (default image) in the foreground

`nfc-lvgl-app` writes its log to `/tmp/nfc-lvgl-app.log` (tmpfs, truncated on every start). It is started even if the device node does not appear: if the node is missing or the NFC stack fails to initialize, the app keeps running and shows "NFC not available", so the UI and OTA updates stay available.

## Touch Integration (FT6336U)

The touchscreen uses a FocalTech FT6336U controller connected via I2C0 at address 0x48. The kernel driver `edt_ft5x06` handles the hardware, exposing touch events through the Linux input subsystem.

### Hardware Configuration

| Parameter | Value |
|-----------|-------|
| Controller | FocalTech FT6336U |
| I2C Bus | I2C0 (i2c_vc) |
| I2C Address | 0x48 |
| Interrupt GPIO | GPIO25 (falling edge) |
| Reset GPIO | GPIO24 (active-low) |
| Kernel Driver | edt_ft5x06 |
| Input Device | /dev/input/event4 |

### Device Tree Overlay

The touch overlay (`ft6336u-gx040hd.dtbo`) configures:
- I2C address and compatible string (`focaltech,ft6236`)
- Interrupt on GPIO25, falling edge trigger
- Reset control on GPIO24

### LVGL Application Integration

Key implementation details for integrating with LVGL v9.x:

1. **Input Device Setup**: Open `/dev/input/event4` with `O_RDONLY | O_NONBLOCK`

2. **Multitouch Protocol B**: The FT6336U uses Linux MT Protocol B with slots:
   - `ABS_MT_POSITION_X` / `ABS_MT_POSITION_Y` for coordinates
   - `ABS_MT_TRACKING_ID >= 0` indicates touch down, `-1` indicates touch up
   - Also sends `BTN_TOUCH` key events

3. **Coordinate Scaling**: Query touch range using `EVIOCGABS(ABS_MT_POSITION_X/Y)` and scale to display resolution (720x720)

4. **Display Refresh**: After UI changes from touch events, call:
   - `lv_obj_invalidate(obj)` to mark objects for redraw
   - `lv_refr_now(display)` to force immediate refresh

### Touch Event Flow

```
FT6336U Hardware
      │ (I2C0)
      ▼
edt_ft5x06 Kernel Driver
      │ (GPIO25 interrupt)
      ▼
Input Subsystem (/dev/input/event4)
      │ (read() with O_NONBLOCK)
      ▼
LVGL touch_read_cb()
      │ (parse EV_ABS events)
      ▼
LVGL Input Device (LV_INDEV_TYPE_POINTER)
      │
      ▼
LVGL Event System (LV_EVENT_CLICKED, etc.)
```

## Display Brightness (LM3630A Backlight)

The panel backlight is driven by a TI LM3630A on I2C0 (`@0x36`), exposed as
`/sys/class/backlight/backlight-panel/brightness` (0-255). The Settings menu
offers 10 brightness steps (0-100 %) which the app translates into a register
level and persists as `brightness=<step>` in `/data/nfc-terminal.conf`.

### Why a linear mapping feels wrong

The chip runs in *linear mapping mode* (control register `0x00`, bit `LINEAR_A`
set), so the register value is proportional to LED current - and therefore to
luminance. Human brightness perception is not linear in luminance: it follows
roughly a cube-root law. With an evenly spaced level table (`4, 24, 48, …, 248`)
the step from 0 % to 10 % looked like a huge jump while 90 % to 100 % was barely
noticeable.

### Solution: CIE 1931 lightness curve

The steps are spaced evenly in *perceived lightness* $L^*$ (0-100), which the
CIE 1931 standard relates to relative luminance $Y$ (0-1) as:

$$
Y = \begin{cases}
\dfrac{L^*}{903.3} & L^* \le 8 \\[2ex]
\left(\dfrac{L^* + 16}{116}\right)^3 & L^* > 8
\end{cases}
$$

The register level is then $\mathrm{level} = \mathrm{round}(Y \cdot 248)$, where
248 is the LM3630A ceiling at the panel's rated LED current. Step 0 stays at
level 4 (faintly visible so the `+` button can still be found) and is placed on
the same curve - its $L^*_{min}$ is computed from the inverse formula
$L^* = 116\sqrt[3]{Y} - 16$, and the remaining steps interpolate linearly
between $L^*_{min}$ and 100. This yields the near-exponential level table:

| Step | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|------|---|---|---|---|---|---|---|---|---|---|----|
| Level | 4 | 9 | 16 | 27 | 42 | 61 | 85 | 116 | 153 | 196 | 248 |

Each tap on `-`/`+` is now perceived as roughly the same change in brightness.
The implementation lives in `brightness_step_to_level()` in
`package/nfc-lvgl-app/src/main.c`.

## Networking

All interfaces are configured for DHCP in `/etc/network/interfaces`:

| Interface | Hardware | Brought up |
|-----------|----------|------------|
| `eth0` | Native Ethernet (official IO board) | At boot |
| `usb0` | LAN9500A USB Ethernet on the PoE backplate (`smsc95xx`) | By udev when the adapter enumerates |
| `wlan0` | CM4 on-board WiFi (`brcmfmac`) | By udev when the interface appears |

`usb0` and `wlan0` only appear after the network init script has run. They are therefore declared `allow-hotplug`, and the udev rules in `/etc/udev/rules.d/70-usb-ethernet.rules` run `ifup` for them.

### WiFi

WiFi is available on CM4 variants with on-board wireless. Bluetooth stays disabled.

`wpa_supplicant` reads `/data/wpa_supplicant.conf`, so the credentials live on the persistent data partition and survive OTA updates. On first boot the init script `S39wifi-conf` creates this file as a template without a network (regulatory domain `country=DE`). Add a network on the device and reboot:

```bash
wpa_passphrase "MyNetwork" "MyPassword" | grep -v '#psk=' >> /data/wpa_supplicant.conf
reboot
```

The file can also be pre-seeded by mounting the data partition (partition 4) after flashing. Flashing the full image recreates an empty data partition, so the credentials have to be written again afterwards.

## MQTT Client

The nfc-lvgl-app uses the Eclipse Paho C MQTT library with asynchronous operation and automatic reconnection.

### Configuration

| Parameter | Value |
|-----------|-------|
| Broker | mqbase.io (default) |
| Port | 8883 (default, TLS); any other port connects without TLS |
| Username / Password | guest / guest (default) |
| Topic prefix | guest (default) |
| Client ID | `nfc-term-<MAC>` (random suffix if no MAC address is available) |
| Protocol | MQTT 5.0 (async) |
| QoS | 2 |
| Auto-Reconnect | Enabled (1-60s backoff) |

Broker, port, credentials and topic prefix are stored in `/data/nfc-terminal.conf` (`mqtt_addr`, `mqtt_port`, `mqtt_user`, `mqtt_pswd`, `mqtt_prefix`). Broker and port (entered as `host:port`), username and password can also be changed in the Settings menu.

On port 8883 the client connects with TLS and verifies the broker certificate against the system CA bundle (`/etc/ssl/certs/ca-certificates.crt`).

### Topics

| Topic | Description | Retained |
|-------|-------------|----------|
| `<prefix>/data/<MAC>/nfc` | NFC tag events (tagId, type); not sent in Simple Check-in mode | No |
| `<prefix>/data/<MAC>/state` | Device state (on/off) | Yes |
| `<prefix>/data/<TAGID>` | Check-in state of a tag (in/out); Simple Check-in mode only | Yes |

`<prefix>` is the topic prefix (default `guest`); with an empty `mqtt_prefix` the topics start at `data/`. The `<MAC>` is the device's eth0 MAC address without colons (e.g., `DCDCA284B7C8`). The `<TAGID>` is the tag ID without colons.

### Last Will and Testament (LWT)

On connection, the client registers an LWT message:
- **Topic**: `<prefix>/data/<MAC>/state`
- **Payload**: `{"state":"off"}`
- **Retained**: Yes

This ensures the broker publishes the offline state if the device disconnects unexpectedly.

### Auto-Reconnect Behavior

The async MQTT client automatically handles reconnection:
- **Min retry interval**: 1 second
- **Max retry interval**: 60 seconds
- **Backoff**: Exponential between min and max
- **Reconnection trigger**: Automatic on connection loss (no manual intervention required)

When connection is restored, the client automatically publishes `{"state":"on"}` to the state topic.

## I2S MEMS Microphone (Adafruit SPH0645LM4H)

The image supports the [Adafruit I2S MEMS Microphone Breakout](https://www.adafruit.com/product/3421) using the Google VoiceHAT soundcard driver.

### Driver Stack

- **Device tree overlay**: `googlevoicehat-soundcard` (enables I2S and registers ASoC card)
- **Kernel modules**: `snd-soc-bcm2835-i2s` (I2S controller), `snd-soc-googlevoicehat-codec` (codec driver), `snd-soc-rpi-simple-soundcard` (machine driver)
- **config.txt**: `dtparam=i2s=on` and `dtoverlay=googlevoicehat-soundcard`
- **Sample rate**: Fixed at 48 kHz

### Recording

The microphone captures audio at 24 kHz / 16-bit mono WAV (~2.9 MB/min, a 4× reduction vs. the native 48 kHz / 32-bit format). Recording starts automatically when roles are checked in and stops when all roles go idle. Files are named `<TAGID>-YYYYMMDDTHHMMSS.wav` (e.g. `04a23b1c2d3e4f-20260310T143022.wav`) and saved to `/tmp/`.

Record manually from the command line:

```bash
arecord -D dmic -c1 -r 24000 -f S16_LE -t wav -V mono -v recording.wav
```

## OTA Updates (RAUC)

The image uses [RAUC](https://rauc.io/) for robust over-the-air (OTA) updates with an A/B partition scheme. Updates are atomic - the system either boots the new version or automatically stays on the old one.

### Partition Layout

```
┌────────────┬────────────┬────────────┬────────────┐
│    boot    │  rootfs_a  │  rootfs_b  │    data    │
│   (FAT32)  │   (ext4)   │   (ext4)   │   (ext4)   │
│    64 MB   │   96 MB    │   96 MB    │   16 MB    │
│  /dev/     │  /dev/     │  /dev/     │  /dev/     │
│  mmcblk0p1 │  mmcblk0p2 │  mmcblk0p3 │  mmcblk0p4 │
├────────────┼────────────┼────────────┼────────────┤
│  Active    │  Slot A    │  Slot B    │  Persistent│
│  kernel,   │  rootfs +  │  rootfs +  │  state,    │
│  DTBs,     │  kernel,   │  kernel,   │  rauc.     │
│  overlays, │  DTBs,     │  DTBs,     │  status,   │
│  firmware, │  overlays  │  overlays  │  app and   │
│  boot.ini, │  (factory  │  (empty    │  WiFi      │
│  cmdline   │   image)   │  initially)│  settings  │
└────────────┴────────────┴────────────┴────────────┘
```

- **boot**: Shared boot partition with firmware (`start4.elf`, `fixup4.dat`), boot state (`boot.ini`, `cmdline.txt`), and a copy of the **active** slot's kernel, DTB, overlays and `config.txt`. The boot partition is 64 MB to accommodate the kernel image (~22 MB) plus a temporary copy during RAUC updates.
- **rootfs_a / rootfs_b**: A/B root filesystem slots. Each slot contains the complete rootfs **plus** the kernel (`/boot/Image`), device tree (`/boot/bcm2711-rpi-cm4.dtb`), overlays (`/boot/overlays/`) and firmware configuration (`/boot/config.txt`). This makes RAUC bundles fully self-contained - a single rootfs update carries the matching kernel and boot configuration. The factory image populates slot A; slot B is left empty for the first OTA update.
- **data**: Persistent partition mounted at `/data`, stores `rauc.status`, the application settings (`nfc-terminal.conf`), WiFi credentials (`wpa_supplicant.conf`) and the NFC stack's state, and survives updates.

### How A/B Updates Work

1. The RPi CM4 firmware reads `cmdline.txt` from the boot partition at power-on - this selects which rootfs partition to mount via the `root=` parameter.
2. RAUC detects the currently booted slot by reading `rauc.slot=A|B` from `/proc/cmdline`.
3. When an update bundle is installed, RAUC writes the new rootfs image to the **inactive** slot.
4. RAUC calls the custom boot handler (`rauc-boot-handler`) to set the new slot as primary - this rewrites `cmdline.txt` to point to the new partition **and** syncs the kernel (`Image`), device tree (`bcm2711-rpi-cm4.dtb`), overlays and `config.txt` from the new slot's `/boot/` directory to the shared boot partition. The files are copied first; if a copy fails, the slot is not switched, the update is reported as failed and the current slot stays active.
5. On reboot, the firmware boots into the updated slot with the matching kernel, device trees and boot configuration.
6. An init script (`S99rauc`) calls `rauc status mark-good` after a successful boot, confirming the update.

Since the RPi CM4 uses the Raspberry Pi firmware bootloader (not U-Boot or Barebox), a custom bootloader backend script manages slot selection by rewriting `cmdline.txt` and tracking state in `boot.ini` on the FAT boot partition.

> **Note**: `config.txt` on the boot partition is replaced on every slot switch, so manual edits on the device are lost with the next update. Make permanent changes in `board/nfc-terminal/config.txt`. The sync is done by the boot handler of the running system. Images from before the PN7160 migration do not sync `config.txt` and target different hardware, so updating them to this image over the air is not supported.

### System Configuration

RAUC system config is at `/etc/rauc/system.conf` on the target:

```ini
[system]
compatible=nfc-terminal-cm4
bootloader=custom
statusfile=/data/rauc.status
bundle-formats=-plain
max-bundle-download-size=100663296

[keyring]
path=/etc/rauc/ca.cert.pem

[handlers]
bootloader-custom-backend=/usr/lib/rauc/rauc-boot-handler

[slot.rootfs.0]
device=/dev/mmcblk0p2
type=ext4
bootname=A

[slot.rootfs.1]
device=/dev/mmcblk0p3
type=ext4
bootname=B
```

Key settings:
- **compatible**: Bundles must match `nfc-terminal-cm4` or they are rejected
- **bundle-formats=-plain**: Only verity-signed bundles accepted (plain format disabled for security)
- **bootloader=custom**: Uses the shell script backend at `/usr/lib/rauc/rauc-boot-handler`

### Certificate Management

RAUC uses X.509 certificates for bundle verification. The target device has a CA certificate (keyring) installed at `/etc/rauc/ca.cert.pem`, and only bundles signed with a certificate chaining to this CA are accepted.

#### Development Certificates

Generate development certificates for testing:

```bash
cd board/nfc-terminal/rauc
./certgen.sh
```

This creates `board/nfc-terminal/rauc/certs/`:
- `ca.key.pem` / `ca.cert.pem` - Certificate Authority (keyring)
- `signing.key.pem` / `signing.cert.pem` - Bundle signing key/cert

> **Security**: The `certs/` directory is gitignored. Never commit private keys. For production, use a proper PKI with an HSM or secure key storage.

#### Production Certificates

For production deployments:

1. Generate a production CA with a strong key stored in an HSM
2. Create separate signing certificates per release channel
3. Replace `board/nfc-terminal/rauc/certs/ca.cert.pem` with your production CA certificate before building the image
4. Keep signing keys on a secure build server only

### Creating Update Bundles

Update bundles are SquashFS images containing the new rootfs, signed with the signing certificate.

#### 1. Build the image

```bash
./build.sh
```

#### 2. Create a RAUC bundle manifest

Create a temporary directory with the manifest and rootfs:

```bash
mkdir -p /tmp/rauc-bundle
cat > /tmp/rauc-bundle/manifest.raucm << 'EOF'
[update]
compatible=nfc-terminal-cm4
version=1.0.0

[bundle]
format=verity

[image.rootfs]
filename=rootfs.ext4
type=ext4
EOF

cp buildroot/output/images/rootfs.ext4 /tmp/rauc-bundle/
```

#### 3. Sign and create the bundle

```bash
buildroot/output/host/bin/rauc bundle \
    --cert=board/nfc-terminal/rauc/certs/signing.cert.pem \
    --key=board/nfc-terminal/rauc/certs/signing.key.pem \
    /tmp/rauc-bundle \
    buildroot/output/images/nfc-terminal.raucb
```

#### 4. Verify the bundle (optional)

```bash
buildroot/output/host/bin/rauc info \
    --keyring=board/nfc-terminal/rauc/certs/ca.cert.pem \
    buildroot/output/images/nfc-terminal.raucb
```

### Installing Updates

#### Local Update via SSH

Copy the bundle to the device and install:

```bash
# Copy bundle to device
scp buildroot/output/images/nfc-terminal.raucb root@<device-ip>:/tmp/

# SSH into device and install
ssh root@<device-ip>
rauc install /tmp/nfc-terminal.raucb

# Reboot to activate the update
reboot
```

#### Network Update via HTTP(S)

Host the bundle on an HTTP server and install directly from the URL:

```bash
# On the build host - serve bundles
cd buildroot/output/images
python3 -m http.server 8080

# On the device - install from network
rauc install http://<host-ip>:8080/nfc-terminal.raucb
```

For production, use an HTTPS server with a proper TLS certificate.

### Checking Update Status

```bash
# Show full slot status
rauc status

# Example output:
# === System Info ===
# Compatible:  nfc-terminal-cm4
# Booted from: rootfs.0 (A)
#
# === Slot Status ===
# o [rootfs.0] (/dev/mmcblk0p2, ext4, booted)
#     bootname: A
#     boot status: good
# o [rootfs.1] (/dev/mmcblk0p3, ext4, inactive)
#     bootname: B
#     boot status: bad

# Show only the booted slot
rauc status --detailed

# Mark current slot as good (done automatically by S99rauc init script)
rauc status mark-good

# Mark current slot as bad (triggers rollback on next reboot)
rauc status mark-bad
```

### Testing the Full Update Cycle

#### Test 1: First OTA Update (populates slot B)

```bash
# 1. Flash the factory image to eMMC
# 2. Boot the device - it starts on slot A

# On device:
rauc status
# → Booted from rootfs.0 (A), rootfs.1 (B) is inactive/bad

# 3. Make a change to the rootfs (e.g., bump version) and create a new bundle
# 4. Install the update
rauc install /tmp/nfc-terminal.raucb
# → RAUC writes to slot B, sets B as primary

# 5. Reboot
reboot
# → Device boots from slot B

# 6. Verify
rauc status
# → Booted from rootfs.1 (B), rootfs.0 (A) is still good
```

#### Test 2: Rollback (mark current slot bad)

```bash
# On device (booted from slot B):
rauc status mark-bad
reboot
# → Device boots back to slot A (the last known-good slot)
```

#### Test 3: Verify boot state persistence

```bash
# Check boot state file on the boot partition
cat /boot/boot.ini
# → Shows PRIMARY, A_OK, A_ATTEMPTS, B_OK, B_ATTEMPTS

# Check kernel command line
cat /proc/cmdline
# → Shows root=/dev/mmcblk0p2 or p3, and rauc.slot=A or B
```

### RAUC OTA Troubleshooting

#### Bundle installation fails with "incompatible"

The bundle's `compatible` field must exactly match the system config. Check:
```bash
rauc info /tmp/update.raucb   # on host or device
cat /etc/rauc/system.conf     # on device
```

#### Bundle rejected with signature error

The bundle must be signed with a certificate that chains to the CA keyring on the device:
```bash
# Verify the keyring matches
openssl x509 -in /etc/rauc/ca.cert.pem -noout -subject
# Compare with the CA used to sign the bundle
```

#### Boot handler errors

Check that the boot handler is executable and functional:
```bash
# Test handler commands manually
/usr/lib/rauc/rauc-boot-handler get-current    # Should print A or B
/usr/lib/rauc/rauc-boot-handler get-primary     # Should print A or B
/usr/lib/rauc/rauc-boot-handler get-state A     # Should print good or bad

# Check boot partition is mounted
mountpoint /boot

# Check boot state
cat /boot/boot.ini
```

#### Device stuck on wrong slot

Manually fix the boot state:
```bash
# Mount boot partition if needed
mount -t vfat /dev/mmcblk0p1 /boot

# Manually set primary slot to A
/usr/lib/rauc/rauc-boot-handler set-primary A

# Verify cmdline.txt was updated
cat /boot/cmdline.txt
# → root=/dev/mmcblk0p2 ... rauc.slot=A

reboot
```

#### Checking available space

```bash
# Check rootfs usage (must fit in 96MB)
df -h /

# Check data partition
df -h /data
```

## Credentials

- **Username**: root
- **Password**: nfc-terminal

## Customization

### Adding Packages

Edit `configs/nfc_terminal_cm4_defconfig` or use `make menuconfig`.

### Kernel Configuration

Modify `board/nfc-terminal/linux.config.fragment` for kernel options.

### Boot Configuration

Edit `board/nfc-terminal/config.txt` for Raspberry Pi boot parameters.

## Troubleshooting

### Display not working

```bash
# Check kernel messages
dmesg | grep -E "(st7703|dsi|panel|vc4|lm3630a)"

# Verify overlays in device tree
ls /proc/device-tree/soc/dsi@*/

# Check the backlight (the display stays dark if the LM3630A is not found)
ls /sys/class/backlight/    # Should show backlight-panel
i2cdetect -y 0              # Should show 36 or UU
```

### Touch not responding

```bash
# Check I2C devices
i2cdetect -y 0    # Should show 0x48

# Check touch input device exists
ls -la /dev/input/event*

# Read raw touch events (hex dump)
cat /dev/input/event0 | hexdump -C
```

### I2C Issues

```bash
# List I2C buses
ls /dev/i2c-*

# Scan for devices
i2cdetect -y 1
```

### NFC Issues

```bash
# Check if kernel module loaded
lsmod | grep nxpnfc

# Verify device node exists
ls -la /dev/nxpnfc

# Check kernel messages for NFC driver
dmesg | grep -i nfc

# View application log (nfc-lvgl-app)
cat /tmp/nfc-lvgl-app.log

# Verify NFC chip on I2C bus (should show 28 or UU)
i2cdetect -y 1

# Check GPIO status (IRQ, VEN, DWL_REQ)
mount -t debugfs none /sys/kernel/debug 2>/dev/null
grep nfc_gpio /sys/kernel/debug/gpio

# Enable NCI traces in the application output (NFC init is slow once after the file changes)
sed -i 's/^\(NXPLOG_NCI[XR]_LOGLEVEL\)=.*/\1=0x03/' /etc/libnfc-nxp.conf

# Manually test NFC polling (first stop the application that init respawns on tty1)
sed -i 's|^tty1::respawn|#tty1::respawn|' /etc/inittab && kill -HUP 1
killall nfc-lvgl-app nfcDemoApp 2>/dev/null
nfcDemoApp poll
# Afterwards remove the '#' from /etc/inittab again and reboot
```

## References

- [Buildroot Manual](https://buildroot.org/downloads/manual/manual.html)
- [RAUC Documentation](https://rauc.readthedocs.io/en/latest/)
- [RAUC Buildroot Integration](https://rauc.readthedocs.io/en/latest/integration.html#buildroot)
- [Carrier Board](https://github.com/dotstartech/wall-panel)
- [ST7703 Display Driver](https://github.com/dotstartech/st7703-gx040hd-driver)
- [libnfc-nci (NXP)](https://github.com/NXPNFCLinux/linux_libnfc-nci)
- [nxpnfc Kernel Driver (NXP)](https://github.com/NXPNFCLinux/nxpnfc)
- [NXP PN7160 Linux Porting Guide (AN13287)](docs/AN13287.pdf)
- [Raspberry Pi Device Trees](https://www.raspberrypi.com/documentation/computers/configuration.html#device-trees-overlays-and-parameters)
- [CM4 Datasheet](https://datasheets.raspberrypi.com/cm4/cm4-datasheet.pdf)
