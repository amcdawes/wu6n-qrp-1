#!/usr/bin/env bash
# ==============================================================================
# WU6N Silent Key Rig - Firmware Preservation Script
# Target: Adafruit Pro Trinket 5V (ATmega328P) via USB (USBtiny bootloader)
#
# CRITICAL SAFETY NOTE:
# This script is strictly READ-ONLY. It uses:
#   -n : Test/No-write mode (avrdude will NEVER write to the device)
#   -D : Disable auto-erase for flash memory
#   -U <mem>:r:... : Explicitly READ ONLY operations
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AVRDUDE="${SCRIPT_DIR}/bin/avrdude"
CONF="${SCRIPT_DIR}/bin/avrdude.conf"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
OUTDIR="${SCRIPT_DIR}/backups/${TIMESTAMP}"

mkdir -p "${OUTDIR}"

echo "=========================================================="
echo "   WU6N Silent Key QRP Rig - Firmware Backup Tool        "
echo "=========================================================="
echo "Safety Flags Active:"
echo "  -n (NO WRITE - protects MCU from any write operations)"
echo "  -D (NO AUTO ERASE - prevents chip erase)"
echo "  :r (READ memory contents only)"
echo ""
echo "Output Directory: ${OUTDIR}"
echo "=========================================================="
echo ""
echo "INSTRUCTIONS FOR ADAFRUIT PRO TRINKET:"
echo "1. Connect the Pro Trinket to USB."
echo "2. Press the physical RESET button on the Pro Trinket board."
echo "   The red onboard LED will begin 'pulsing' / 'breathing'."
echo "3. You have a ~10-second bootloader window while it pulses."
echo "=========================================================="
read -rp "Press RESET on the board now, then press ENTER here immediately..."

echo ""
echo "[*] Reading Flash memory from ATmega328P..."
if "${AVRDUDE}" -C "${CONF}" -c usbtiny -p m328p -n -D \
    -U flash:r:"${OUTDIR}/flash_backup.hex":i \
    -U flash:r:"${OUTDIR}/flash_backup.bin":r; then
    echo "[✓] Flash memory backup SUCCESSFUL!"
else
    echo "[!] Flash memory read returned an error. See output above."
fi

echo ""
echo "=========================================================="
echo "[*] Attempting EEPROM and Fuses Backup..."
echo "Note: The Pro Trinket bootloader may require you to press"
echo "      RESET again if it exited after the flash read."
echo "=========================================================="
read -rp "Press RESET again on the board, then press ENTER immediately..."

if "${AVRDUDE}" -C "${CONF}" -c usbtiny -p m328p -n -D \
    -U eeprom:r:"${OUTDIR}/eeprom_backup.hex":i \
    -U eeprom:r:"${OUTDIR}/eeprom_backup.bin":r \
    -U lfuse:r:"${OUTDIR}/lfuse.hex":h \
    -U hfuse:r:"${OUTDIR}/hfuse.hex":h \
    -U efuse:r:"${OUTDIR}/efuse.hex":h \
    -U lock:r:"${OUTDIR}/lock.hex":h; then
    echo "[✓] EEPROM & Fuses backup SUCCESSFUL!"
else
    echo "[!] EEPROM/Fuse read completed with notices (some bootloaders only expose Flash over USBtiny)."
fi

echo ""
echo "=========================================================="
echo "Preservation Summary & Checksums (${OUTDIR}):"
echo "=========================================================="
cd "${OUTDIR}"
for f in *; do
    if [ -f "$f" ]; then
        sha256sum "$f"
    fi
done

echo ""
echo "Preservation complete! All files saved safely in:"
echo "${OUTDIR}"
