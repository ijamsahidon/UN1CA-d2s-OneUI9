# UN1CA One UI 9.0 for Samsung Galaxy Note 10+ (`d2s` / `SM-N975F`)

> **Galaxy S26 Ultra (`SM-S948B`, Android 17 / One UI 9.0) port engineered for the Exynos 9825 Samsung Galaxy Note 10+ (`d2s` / `SM-N975F`).**

[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](https://www.gnu.org/licenses/gpl-3.0)

## Build Summary

| Component | Details |
| :--- | :--- |
| **Target Device** | Samsung Galaxy Note 10+ Exynos 9825 (`d2s` / `SM-N975F` ONLY — **not** `d2x` 5G, `d2q` Snapdragon, or `d1` Note 10) |
| **Source OS Base** | Galaxy S26 Ultra (`SM-S948B/XME`) — `S948BXXS7BZL3` (One UI 9.0 / Android 17 / API 37, Dec 2026 security patch) |
| **Target Vendor Base** | Galaxy Note 10+ (`SM-N975F/XME`) — `N975FXXU9HXJ2` (Android 12 / VNDK 31 / FCM 3) + Exynos 9825 upgraded vendor HALs |
| **Multilib / Audio Bridge** | Galaxy S23 FE (`SM-S711B/EUX`) — `S711BXXSLGZL2` (ARM32 runtime APEX merge + HIDL 6.0 audio & spatializer bridge) |
| **Kernel** | `ExtremeKRNL v2.0` (Linux 4.14 with BPF, Binder, EROFS, F2FS, and PROCA patches; **no** KernelSU Manager app preloaded) |
| **CSC / Region** | OXM Multi-CSC (`XME` Malaysia default) with Call Recording, Real-Time Network Speed, 5GHz Hotspot, and Camera Shutter Sound menu |
| **Partition Layout** | Physical non-dynamic partitions (`system` / `prism` / `optics` as **EXT4**, `vendor` / `product` / `odm` as **EROFS `lz4hc,9`**) |

---

## Key Port Fixes & Engineering Highlights

### Boot & Hardware Bring-up (`d2s` Exynos 9825 on Android 17)
- **Native Flagship Parity from S26 Ultra**: Ultrasonic in-display fingerprint (FOD), WQHD+ MultiResolution (`560 / 420 / 280` DPI), Hardware mDNIe, HDR Effect, and native One UI 9 S Pen (`AirCommand`) match `d2s` hardware natively.
- **Gralloc 2.x / ION Restoration**: Patched all three `api > 35` mapper gates in S26 Ultra's `libui.so` and inside `com.google.android.media.swcodec.apex`, plus restored `/dev/ion` SELinux contexts and target `libion.so` (32/64-bit).
- **Linux 4.14 Kernel Compatibility**:
  - Patched `libzygote.dylib.so` capability bounding-set mask from `0..40` to `0..37` (`CAP_AUDIT_READ`) to prevent AppZygote `EINVAL` panics.
  - Patched `netd` `posix_spawn` flags (`POSIX_SPAWN_CLOEXEC_DEFAULT` → `POSIX_SPAWN_USEVFORK`) so Wi-Fi Hotspot `dnsmasq` spawns cleanly without `close_range()`.
  - Installed bind-mounted `NetBpfLoad` + `libservice-connectivity.so` compatibility layer (8 verified ARM64 patches) and `/metadata` tmpfs mount for Aconfig.
- **Audio & 32-bit Vendor Closure**: Merged 32-bit Bionic runtime into `com.android.runtime.apex` and bridged HIDL 6.0 audio HALs (`android.hardware.audio@6.0`, `effect@6.0`, `libswspatializer.so`).
- **Camera, Video & Thermals**: Kept stock signed Note 10+ `SamsungCamera.apk` with One UI 4.1 API spoof, patched `libstagefright.so` `ACodec::reconfigEncoder4OtherApps` FORTIFY bounds (`512 -> 254` bytes), restored Note 10+ `siop_davinci2_exynos9820` thermal policies re-encrypted for Android 17 SDHMS, and restored FCM level 3/4 compatibility matrices + HIDL health 2.1.
- **Knox / Security Compatibility**: Disabled unsupported KnoxGuard and Knox Matrix/Fkeymaster consumers, enabled Secure Folder on unlocked `d2s`, applied scoped platform signature bridge in `services.jar`, and stripped Qualcomm SM8850/QTI daemons and Hexagon NPU weights.
- **Android 17 DEX 041 Container Support**: Updated [apktool.sh](scripts/apktool.sh) and [dex_inventory.py](scripts/internal/dex_inventory.py) for 0-based DEX 041 sub-DEX entries (`classes.dex/0`, `classes.dex/1`) with 100% lossless DEX inventory verification.

### Smoothness & Performance Tuning (`unica/mods/performance_d2s`)
- **Mali-G76 SkiaVK Vulkan Pipeline**: `debug.hwui.renderer=skiavk`, `debug.renderengine.backend=skiavkthreaded`, `ro.hwui.use_vulkan=true`, and Live Blur + flagship 3D transitions preserved.
- **60Hz Frame Pacing**: Tuned SurfaceFlinger backpressure, HWC composition prediction, and 3 acquired frame buffers for zero-stutter 60Hz scrolling on `d2s`.
- **ART & UFS 3.0 Fast Boot / App Launch**: `speed-profile` compilation with 6/8 `dex2oat` threads, IORap readahead, and `zz_perf_d2s.rc` boot-completed tuning (`read_ahead_kb=128`, `vm.page-cluster=0`, `vm.swappiness=60`).
- **12 GB RAM Multitasking**: Tuned Samsung DHA (`dha_cached_max=20`, `dha_empty_max=42`), LMKD PSI stall thresholds, Android App Freezer, and disabled Phantom Process Killer.
- **Galaxy AI Cloud-Fallback**: Enabled Now Brief, Now Bar, Now Nudge, Writing/Drawing/Photo Assist, Audio Eraser, Interpreter, and Live Translate (`AI_VERSION=20261`, `AI_NUDGE_VERSION=20263`) with safe cloud fallback (`GENAI_SUPPORT_OFFLINE_LANGUAGEMODEL=FALSE`).

### Offline Verification Suite (6/6 Passed)
Every build is verified offline before ZIP packaging by:
1. `validate_multilib_firmware.py` (67/67 checks)
2. `validate_work_dir.py` (1,929 property contexts, 452 vendor ELF32 files, 12 core binaries, scoped APK signatures, `apksigner` stock camera check, FCM=3, ueventd, binary patches)
3. `validate_vintf_compat.py` (FCM=3, 11 required HAL instances, 91 declared instances)
4. `validate_audio_contract.py` (16/16 checks, 13/13 bridge hashes, 12/12 `d2s` audio blobs)
5. `validate_elf32_closure.py` (32-bit linker & symbol closure — 0 missing)
6. `validate_elf32_closure.py --bitness 64` (262 64-bit executables — 0 missing libraries or symbols)

---

## Flashing Instructions

Read the full step-by-step guide in **[docs/FLASHING_GUIDE.md](docs/FLASHING_GUIDE.md)** before flashing.

> **IMPORTANT:** You **must** flash **EternityROM RepartitionerV3** (to expand `/system` to 9.4 GB) and perform **Wipe → Format Data** in TWRP for a clean boot. Back up your **EFS** partition first!

---

## Building from Source (Linux x86_64, 100% Userspace — No `sudo mount` Required)

```bash
# 1. Initialize build tools
./external/make.sh

# 2. Configure build environment for Galaxy Note 10+ (d2s)
export IMPULSE_DONOR_API=37
export IMPULSE_DONOR_RELEASE=17
export IMPULSE_DONOR_BUILD="S948BXXS7BZL3/S948BOXM7BZL3/S948BXXS7BZL3/S948BXXS7BZL3"
export INCLUDE_KERNELSU_MANAGER=false
source buildenv.sh d2s

# 3. Download and extract source (S26 Ultra), target (Note 10+), and multilib (S23 FE) firmwares
./scripts/download_fw.sh
./scripts/extract_fw.sh

# 4. Assemble, patch, validate, and build the TWRP-flashable ROM ZIP
./scripts/make_rom.sh --force
```

---

## Credits & Licensing

Licensed under the **GNU General Public License v3.0 (GPLv3)** — see [LICENSE](LICENSE).

- **[Salvo Giangreco (salvogiangri)](https://github.com/salvogiangri/UN1CA)** — Original UN1CA build system, patches, and tools
- **[Ocin4ever (EternityROM)](https://github.com/Ocin4ever/EternityROM)** — Exynos 9825 (`d2s`) vendor HAL upgrades, TrustZone/camera fixes, and RepartitionerV3
- **[ExtremeXT (ExtremeROM / ExtremeKRNL)](https://github.com/ExtremeXT)** — `ExtremeKRNL v2.0` kernel for Exynos 9825 and `android-tools`
- **[TomasULR (ImpulseROM)](https://github.com/TomasULR/ImpulseROM)** — Android 16/17 `d2s` bring-up contracts, lossless DEX verification, NetBpfLoad/Audio/VINTF validators, and legacy kernel compatibility patches
- **Samsung Electronics** — Stock firmwares (`SM-S948B`, `SM-N975F`, `SM-S711B`)
