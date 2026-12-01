# WU6N (SK) Homebrew QRP-1 Rig
## A restoration & preservation project

A collaborative preservation and restoration project for a one-of-a-kind homebrew QRP (low-power amateur radio) transceiver built by **WU6N**.

---

## 📻 About the Project

This custom homebrew transceiver was built by amateur radio operator **WU6N**. To honor and preserve his craftsmanship and contributions to the amateur radio community, we are documenting the hardware, archiving the firmware, and (hopefully!) restoring the transceiver to working order.

The rig's digital controller is powered by an **Adafruit Pro Trinket 5V** (Microchip ATmega328P microcontroller running at 16 MHz with a USBtiny bootloader).

---

## ⚡ Current Status & Help Wanted: Power Supply Rail Issue

### **The Symptom**
* **USB Power**: When 5V is supplied via the Pro Trinket's micro-USB port, the microcontroller powers on, runs its bootloader, and successfully executes the radio controller sketch. The display and controller logic operate as expected.
* **9V DC Jack**: When external power (9V–12V DC) is connected to the PCB's DC barrel jack, the board has **no power / no signs of life**.

### **Suspected Culprits / Debugging Checklist**
1. **DC Jack Polarity & Switch Contact**: Checking whether the DC jack is center-positive or center-negative, and verifying the internal spring-switch contact isn't bent or oxidized.
2. **Reverse Polarity Protection**: Locating the series protection diode (e.g., 1N400x or Schottky) or blown crowbar diode/fuse near the power input.
3. **Power Switch**: Tracing continuity from the DC jack through any front-panel power toggle/rocker switch.
4. **Voltage Regulation (5V Rail)**: Checking whether 9V feeds:
   * An off-board / on-PCB linear regulator (e.g., LM7805 in TO-220 or 78L05) stepping down to 5V before the Trinket's `5V` pin, OR
   * The Pro Trinket's onboard `BAT+` / `VBAT` pin (MIC5222 LDO), which may have a blown regulator or failed trace.
5. **Cold solder joints / fractured traces** on the power rails.

> **Are you familiar with WU6N's designs or recognize this board layout?**
> If you have schematics, build notes, or recognize the RF or controller topology of this rig, please open an Issue or pull request!

---

## 💾 Preserved Firmware & Controller Data

The firmware, EEPROM, and configuration fuses were safely extracted via AVRDUDE in non-destructive read-only mode (`-n` `--test-memory` and `-D` `--noerase`):

* **Flash Firmware**: [`backups/20261130_142519/flash_backup.hex`](backups/20261130_142519/flash_backup.hex) (32,768 bytes)
* **EEPROM Configuration**: [`backups/20261130_142519/eeprom_backup.hex`](backups/20261130_142519/eeprom_backup.hex) (1,024 bytes)
* **ATmega328P Fuses**:
  * Low Fuse: `0xFF` (External 16 MHz crystal oscillator)
  * High Fuse: `0xD0` (4 KB bootloader, SPI programming enabled)
  * Extended Fuse: `0xFD` / `0x05` (Brown-out detector ~2.7V)
  * Lock Byte: `0xCF`

### Identified Firmware Features
Inspection of the binary reveals the controller manages:
- **Frequency & VFO**: `TXF=`, `STEP =`, `MENU B I RIT`, `RIT=+`, `RIT=`
- **Morse Code (CW) Keyer**: `CW WPM =` (internal electronic keyer)
- **T/R Sequencing**: `R OFST=` (Receiver Offset), `HNG TIME=` (QSK hang time), `TRANSMITTING`, `OUT OF BAND!`
- **Display**: `BACKLITE=`, user menus

---

## 📸 Photos & Hardware Inspection

<table>
  <tr>
    <td align="center"><img src="photos/IMG_1415.png" alt="Controller front panel with frequency displayed" width="320"><br>Controller front panel</td>
    <td align="center"><img src="photos/IMG_1411.png" alt="Reverse side of the controller PCB" width="320"><br>Controller PCB, reverse side</td>
    <td align="center"><img src="photos/IMG_1408.png" alt="Close-up of components on the controller PCB" width="320"><br>Controller PCB detail</td>
  </tr>
</table>

---

## 🛠️ Repository Contents
* `backups/`: Clean flash and EEPROM dumps with SHA-256 integrity checksums.
* `backup_firmware.sh`: Read-only script for dumping Pro Trinket firmware safely.
* `99-adafruit-trinket.rules`: Linux udev rule for USBtinyISP permissions without root.
* `photos/`: High-resolution photographs of the transceiver build and board layout.
