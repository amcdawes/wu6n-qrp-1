# WU6N Silent Key Homebrew QRP Rig - Firmware Preservation

## Overview
This repository contains tools and instructions to safely read and preserve the firmware from the **Adafruit Pro Trinket 5V (ATmega328P)** microcontroller board embedded inside the WU6N homebrew QRP rig.

---

## Absolute Safety Guarantees (DO NOT OVERWRITE)
To ensure the historical firmware is preserved and never overwritten or corrupted:
1. **`-n` (No-Write Mode)**: AVRDUDE will never perform any write operation to the chip.
2. **`-D` (Disable Auto-Erase)**: AVRDUDE will never issue a chip-erase command.
3. **`-U <memory>:r:<file>:<format>`**: Explicit `:r:` operator ensures only memory READ operations are executed.
4. **No `:w:` or `-e` flags**: Write and erase flags are strictly omitted.

---

## Hardware Architecture & Bootloader Details
* **Microcontroller**: Microchip / Atmel ATmega328P (16 MHz @ 5V).
* **USB Interface**: Adafruit V-USB software implementation acting as a **USBtinyISP** (`VID: 0x1781`, `PID: 0x0c9f`).
* **Bootloader Window**: When the physical **RESET** button on the Pro Trinket is pressed, the red LED pulses ("breaths") for approximately **10 seconds**. During this 10-second active window, AVRDUDE can connect via USB.

---

## Setup & USB Permissions

On Linux (AlmaLinux / RHEL / Fedora), access to raw USB devices requires proper permissions.

### Option A: Install UDEV Rule (Recommended)
Copy the included rule to `/etc/udev/rules.d/` and reload:
```bash
sudo cp 99-adafruit-trinket.rules /etc/udev/rules.d/
sudo udevadm control --reload-rules
sudo udevadm trigger
```
After this, any member of the `dialout` group can communicate with the Trinket without root permissions.

### Option B: Run with Sudo Directly
You can run the backup script with `sudo`:
```bash
sudo ./backup_firmware.sh
```

---

## Direct AVRDUDE Commands

If you prefer to run the commands directly:

### 1. Read Flash Memory (Application Code)
Press RESET on the Pro Trinket, then immediately run:
```bash
./bin/avrdude -C ./bin/avrdude.conf -c usbtiny -p m328p -n -D \
  -U flash:r:wu6n_flash.hex:i \
  -U flash:r:wu6n_flash.bin:r
```

### 2. Read EEPROM Memory (Calibration, Settings, Call sign, Frequencies)
Press RESET on the Pro Trinket, then immediately run:
```bash
./bin/avrdude -C ./bin/avrdude.conf -c usbtiny -p m328p -n -D \
  -U eeprom:r:wu6n_eeprom.hex:i \
  -U eeprom:r:wu6n_eeprom.bin:r
```

### 3. Read Fuses and Lock Bits
```bash
./bin/avrdude -C ./bin/avrdude.conf -c usbtiny -p m328p -n -D \
  -U lfuse:r:wu6n_lfuse.hex:h \
  -U hfuse:r:wu6n_hfuse.hex:h \
  -U efuse:r:wu6n_efuse.hex:h \
  -U lock:r:wu6n_lock.hex:h
```
