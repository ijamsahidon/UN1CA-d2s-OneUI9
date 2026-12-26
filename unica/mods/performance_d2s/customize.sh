#!/usr/bin/env bash
#
# Exynos 9825 (Galaxy Note 10+ d2s: 8-core 7nm, 12GB LPDDR4X, Mali-G76 MP12, UFS 3.0)
# Smoothness, Frame Pacing & Fast-Boot Performance Optimization Module
#

LOG_STEP_IN "- Applying Exynos 9825 smoothness & performance optimizations"

# 1. Mali-G76 MP12 Vulkan & SurfaceFlinger 60Hz Frame Pacing
#    Uses Vulkan (SkiaVK) pipeline for lower CPU draw-call overhead and smoother blur/scrolling
#    while avoiding 120Hz LTPO polling overhead on the 60Hz Dynamic AMOLED panel.
SET_PROP "system" "debug.hwui.renderer" "skiavk"
SET_PROP "system" "debug.renderengine.backend" "skiavkthreaded"
SET_PROP "system" "renderthread.skia.reduceopstasksplitting" "true"
SET_PROP "system" "ro.hwui.use_vulkan" "true"
SET_PROP "vendor" "debug.sf.latch_unsignaled" "1"
SET_PROP "vendor" "debug.sf.enable_gl_backpressure" "1"
SET_PROP "vendor" "debug.sf.predict_hwc_composition_strategy" "1"
SET_PROP "vendor" "debug.sf.disable_backpressure" "0"
SET_PROP "vendor" "ro.surface_flinger.max_frame_buffer_acquired_buffers" "3"
SET_PROP "vendor" "ro.surface_flinger.use_content_detection_for_refresh_rate" "false"
SET_PROP "vendor" "ro.surface_flinger.enable_frame_rate_override" "false"
SET_PROP "vendor" "ro.surface_flinger.game_default_frame_rate_override" "60"
SET_PROP "vendor" "ro.surface_flinger.supports_background_blur" "1"

# 2. ART / Dex2Oat Fast Boot & Snappy App Launch (64-bit Zygote + speed-profile)
SET_PROP "system" "dalvik.vm.dex2oat64.enabled" "true"
SET_PROP "system" "dalvik.vm.usejit" "true"
SET_PROP "system" "dalvik.vm.usejitprofiles" "true"
SET_PROP "system" "dalvik.vm.dex2oat-threads" "6"
SET_PROP "system" "dalvik.vm.boot-dex2oat-threads" "8"
SET_PROP "system" "dalvik.vm.image-dex2oat-threads" "6"
SET_PROP "system" "pm.dexopt.install" "speed-profile"
SET_PROP "system" "pm.dexopt.bg-dexopt" "speed-profile"
SET_PROP "system" "pm.dexopt.first-boot" "verify"
SET_PROP "system" "pm.dexopt.boot-after-ota" "verify"
SET_PROP "system" "pm.dexopt.shared" "speed"
SET_PROP "system" "ro.iorapd.enable" "true"
SET_PROP "system" "persist.device_config.runtime_native_boot.iorap_readahead_enable" "true"

# 3. 12GB LPDDR4X RAM Management, ZRAM & Cached App Freezer
SET_PROP "system" "ro.config.dha_cached_max" "20"
SET_PROP "system" "ro.config.dha_empty_max" "42"
SET_PROP "system" "ro.config.dha_lmk_scale" "0.545"
SET_PROP "system" "ro.slmk.use_bg_keeping_policy" "true"
SET_PROP "system" "ro.lmk.psi_partial_stall_ms" "70"
SET_PROP "system" "ro.lmk.psi_complete_stall_ms" "400"
SET_PROP "system" "ro.lmk.thrashing_limit" "100"
SET_PROP "system" "ro.lmk.thrashing_limit_decay" "10"
SET_PROP "system" "persist.sys.fflag.override.settings_enable_monitor_phantom_procs" "false"
SET_PROP "system" "persist.device_config.activity_manager_native_boot.use_freezer" "true"
SET_PROP "system" "ro.sys.fw.bg_apps_limit" "48"

# 4. Reduce Telemetry & Background Wakeup Overhead
SET_PROP "system" "ro.config.knox" "0"
SET_PROP "system" "persist.sys.dalvik.hyperthreading" "true"
SET_PROP "system" "profiler.force_disable_err_rpt" "1"
SET_PROP "system" "profiler.force_disable_ulog" "1"
SET_PROP "system" "logcat.live" "disable"
SET_PROP "system" "ro.kernel.android.checkjni" "0"

# 5. Early & Boot-Completed UFS 3.0 I/O + VM Sysctl Tuning (SELinux-safe init.rc writes)
#    - vm.page-cluster=0 eliminates read-ahead thrashing on ZRAM swap pages
#    - vm.swappiness=60 balances 12GB RAM caching with LZ4 ZRAM compression
#    - read_ahead_kb=128 minimizes UFS 3.0 random-read latency for snappy app cold starts
cat > "$WORK_DIR/system/system/etc/init/zz_perf_d2s.rc" <<'RC'
# Exynos 9825 (d2s) smooth UI & UFS 3.0 I/O tuning
on boot
    write /proc/sys/vm/page-cluster 0
    write /proc/sys/vm/swappiness 60
    write /proc/sys/vm/vfs_cache_pressure 60
    write /proc/sys/vm/dirty_ratio 15
    write /proc/sys/vm/dirty_background_ratio 5

on property:sys.boot_completed=1
    write /sys/block/sda/queue/read_ahead_kb 128
    write /sys/block/sdb/queue/read_ahead_kb 128
    write /sys/block/sdc/queue/read_ahead_kb 128
    write /sys/block/sdd/queue/read_ahead_kb 128
    write /sys/block/dm-0/queue/read_ahead_kb 128
    write /sys/block/dm-1/queue/read_ahead_kb 128
    write /sys/block/sda/queue/iostats 0
    write /sys/block/sda/queue/add_random 0
RC
SET_METADATA "system" "system/etc/init/zz_perf_d2s.rc" 0 0 644 "u:object_r:system_file:s0"

LOG_STEP_OUT
