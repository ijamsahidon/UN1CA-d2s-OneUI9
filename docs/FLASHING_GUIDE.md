# Flashing Guide — UN1CA One UI 9.0 for Samsung Galaxy Note 10+ (`d2s` / `SM-N975F`)

> **WARNING — DEVICE CHECK:** This ROM is strictly for the **Exynos 9825 Samsung Galaxy Note 10+ (`SM-N975F` / codename `d2s`)**.
> Do **NOT** flash on `SM-N976B` (`d2x` 5G), `SM-N975U/U1/W/0` (`d2q` Snapdragon), or `SM-N970F` (`d1` Note 10).

---

## Prerequisites

1. **Unlocked Bootloader** (`OEM Unlock` enabled and bootloader unlocked via Download Mode).
2. **Latest Stock Bit 9 Bootloader & Modem** (`N975FXXU9HXJ2` or newer Bit 9 BL/CP) flashed via Odin so radio, GPS, TrustZone, and modem match the ROM's vendor tree.
3. **Custom Recovery (TWRP)** compatible with Exynos 9825 (`d2s`) and EROFS partitions (e.g., EternityROM / ExtremeROM TWRP build for `d2s`).
4. **EternityROM RepartitionerV3** ZIP for `d2s` (required once to expand physical `/system` to ~9.44 GB / `9437184000` bytes).
5. **ROM Package + Checksum**:
   - `UN1CA_d2s_5.0.0-S26U-OneUI9_YYYYMMDD.zip`
   - `UN1CA_d2s_5.0.0-S26U-OneUI9_YYYYMMDD.zip.sha256`
6. **Full Backup**: Back up all personal photos/files to a PC or microSD card, **and take an EFS backup in TWRP** before making any partition changes!

---

## Step 1: Verify the Download Integrity

Before transferring the ROM to your phone or microSD card, verify the SHA-256 checksum on your PC:

```bash
sha256sum -c UN1CA_d2s_5.0.0-S26U-OneUI9_YYYYMMDD.zip.sha256
```

Wait for `OK` before proceeding.

---

## Step 2: Back Up EFS in TWRP

1. Boot into TWRP (`Power + Volume Up` while connected to a USB cable/PC).
2. Tap **Backup** → select **EFS** (and **Boot** / **DTBO** if desired) → swipe to back up.
3. Copy the `TWRP/BACKUPS/` folder off your phone onto a computer or external microSD card.

---

## Step 3: Repartition `/system` (Mandatory First-Time Step)

Stock Note 10+ `/system` (~5.8 GB) is too small for One UI 9.0. If you have not already repartitioned with **EternityROM RepartitionerV3**:

1. In TWRP, tap **Install** and flash `RepartitionerV3_d2s.zip`.
2. Follow the on-screen confirmation and **reboot back into Recovery** (`Reboot → Recovery`).
3. Verify in TWRP (**Wipe → Advanced Wipe → Repair or Change File System → System**) that `/system` is ~9,000 MB (9.4 GB).

---

## Step 4: Flash UN1CA One UI 9.0

1. Copy `UN1CA_d2s_5.0.0-S26U-OneUI9_YYYYMMDD.zip` to your microSD card or push via `adb push` / MTP.
2. In TWRP, tap **Install** and select the ROM `.zip`.
3. Swipe to confirm flash.
4. When the installer displays the confirmation prompt in the TWRP console, press **Volume Up** to proceed.
5. Wait for all partitions (`system`, `vendor`, `product`, `odm`, `prism`, `optics`), `ExtremeKRNL v2.0` (`boot.img`, `dtb.img`, `dtbo.img`), and `e2fsck`/`resize2fs` post-install expansion to complete.

---

## Step 5: Format Data (Mandatory for Clean Install)

1. Go back to the TWRP main menu → tap **Wipe** → **Format Data** (not just Factory Reset!).
2. Type `yes` and confirm.
3. Tap **Reboot → System**.

---

## First Boot & Post-Install Notes

- **First Boot Time**: Expect **4–7 minutes** on the Samsung logo during the very first boot. Because the prebuilt S26 Ultra boot image is intentionally stripped so ART compiles a fresh AOT profile matching the patched One UI 9 framework on Exynos 9825, `odrefresh` runs once on first boot. Subsequent boots take ~20–30 seconds.
- **CSC / Region**: Default CSC is **OXM Multi-CSC (`XME` Malaysia)** with Call Recording, Real-Time Network Speed, 5GHz Hotspot, and Camera Shutter Sound toggle enabled.
- **Kernel & Optional Root**: `ExtremeKRNL v2.0` is preinstalled **without** the KernelSU Manager app. If you ever want root access later, simply install the official KernelSU / KernelSU-Next Manager APK; otherwise the ROM runs cleanly unrooted with no manager app clutter.
- **Galaxy AI**: Cloud-assisted features (Now Brief, Now Bar, Now Nudge, Writing/Drawing/Photo Assist, Audio Eraser, Interpreter, Live Translate) are enabled with safe Exynos 9825 cloud fallback (`persist.sys.genai.local_llm.enabled=false`). Sign in to a Samsung Account to use cloud AI features.
- **Samsung Notes / Optional Apps**: Samsung Notes, Microsoft Link to Windows, Bixby, and Google apps can be installed/updated directly from Galaxy Store or Google Play Store.

---

## Rolling Back to Stock Firmware

1. Download the official stock `SM-N975F` Bit 9 firmware (`N975FXXU9HXJ2` or newer).
2. Boot into Download Mode and flash **BL**, **AP**, **CP**, and **CSC** (not `HOME_CSC`, with **Re-Partition** checked using the stock PIT extracted from the `CSC` tarball) in Odin to restore the stock partition table.
