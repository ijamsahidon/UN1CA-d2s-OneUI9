#!/usr/bin/env bash
#
# Galaxy S26 Ultra (SM-S948B / SM8850 QTI) -> Galaxy Note 10+ (d2s / Exynos 9825 S.LSI)
# System Compatibility & Galaxy AI Cloud-Fallback Module
#

LOG_STEP_IN "- Applying Galaxy S26 Ultra -> Exynos 9825 compatibility & Galaxy AI tuning"

# 1. Strip Qualcomm SM8850 / QTI system-side daemons, apps, and NPU weights that cannot
#    run on Exynos 9825 and would consume >1 GB of /system or crash-loop at boot.
QTI_STRIP_SYSTEM=(
    "system/app/QtiTelephonyService"
    "system/app/QtiTelephony"
    "system/priv-app/QtiTelephonyService"
    "system/priv-app/CNEService"
    "system/priv-app/dpmserviceapp"
    "system/priv-app/qcrilmsgtunnel"
    "system/priv-app/QualcommVoiceActivation"
    "system/priv-app/HotwordEnrollmentXGoogleWCD9395"
    "system/priv-app/HotwordEnrollmentOKGoogleWCD9395"
    "system/priv-app/HotwordEnrollmentXGoogleWCD9385"
    "system/priv-app/HotwordEnrollmentOKGoogleWCD9385"
    "system/priv-app/HotwordEnrollmentXGoogleWCD9375"
    "system/priv-app/HotwordEnrollmentOKGoogleWCD9375"
    "system/etc/init/qti_ims.rc"
    "system/etc/init/cnd.rc"
    "system/etc/init/dpm.rc"
    "system/etc/init/qcrild.rc"
    "system/etc/permissions/qti_telephony_hidl_wrapper.xml"
    "system/etc/permissions/qti_telephony_utils.xml"
    "system/etc/permissions/qti_libpermissions.xml"
    "system/etc/permissions/telephonyservice.xml"
    "system/etc/permissions/dpmapi.xml"
    "system/etc/permissions/com.qti.dpmframework.xml"
    "system/etc/permissions/cneapiclient.xml"
    "system/etc/permissions/com.quicinc.cne.api.xml"
    "system/priv-app/GameDriver-SM8850"
    "system/priv-app/com.qualcomm.location"
    "system/priv-app/com.qualcomm.qti.services.systemhelper"
    "system/priv-app/DiagMonAgent97"
    "system/system_ext/app/QCC"
    "system/system_ext/priv-app/QtiTelephonyService"
    "system/system_ext/priv-app/dpmserviceapp"
    "system/system_ext/priv-app/qcrilmsgtunnel"
    "system/system_ext/priv-app/ims"
    "system/system_ext/app/QtiTelephony"
    "system/system_ext/app/QColor"
    "system/system_ext/app/QtiSystemService"
    "system/system_ext/etc/permissions/qti_telephony_hidl_wrapper.xml"
    "system/system_ext/etc/permissions/qti_telephony_utils.xml"
    "system/system_ext/etc/permissions/telephonyservice.xml"
    "system/system_ext/etc/permissions/dpmapi.xml"
    "system/system_ext/etc/permissions/com.qti.dpmframework.xml"
    "system/system_ext/etc/permissions/cneapiclient.xml"
)
for item in "${QTI_STRIP_SYSTEM[@]}"; do
    if [ -e "$WORK_DIR/system/$item" ] || [ -L "$WORK_DIR/system/$item" ]; then
        DELETE_FROM_WORK_DIR "system" "$item"
    fi
done

# Strip massive SM8850 Hexagon on-device NPU/camera/AI model packs and store-installable
# S26 Ultra bloat (cannot execute on Exynos 9825 NPU or easily installable from Play/Galaxy
# Store; frees ~1.45 GB of physical /system space so EXT4 fits d2s's 9437184000B limit with
# generous headroom while preserving all S26U wallpapers, Galaxy AI, S Pen, and Camera).
for npu_dir in \
    "system/etc/aifw" \
    "system/etc/llm" \
    "system/etc/genai/models" \
    "system/etc/sllm" \
    "system/etc/mediacontextanalyzer" \
    "system/priv-app/SamsungCoreServices-Stub/oat" \
    "system/saiv/neural_models_qti" \
    "system/lib64/libdualcam_refocus_image.so" \
    "system/lib64/libdualcam_refocus_gallery_59.so" \
    "system/lib64/libgallery_pic_best.arcsoft.so" \
    "system/app/SamsungTTSVoice_ar_AE_m00_ICLM" \
    "system/app/SamsungTTSVoice_es_MX_f00_ICLM" \
    "system/app/SamsungTTSVoice_hi_IN_f00_ICLM" \
    "system/app/SamsungTTSVoice_id_ID_f00_ICLM" \
    "system/app/SamsungTTSVoice_pl_PL_f00_ICLM" \
    "system/app/SamsungTTSVoice_ru_RU_f00_ICLM" \
    "system/app/SamsungTTSVoice_th_TH_f00_ICLM" \
    "system/app/SamsungTTSVoice_vi_VN_f00_ICLM" \
    "system/app/BixbyWakeup" \
    "system/priv-app/Bixby" \
    "system/priv-app/DressRoom" \
    "system/priv-app/YourPhone_P1_5" \
    "system/app/TalkBack" \
    "system/app/LiveTranscribe" \
    "system/app/ARCore" \
    "system/hidden/INTERNAL_SDCARD"
do
    if [ -e "$WORK_DIR/system/$npu_dir" ]; then
        DELETE_FROM_WORK_DIR "system" "$npu_dir"
    fi
done

# 2. Configure One UI 9 Galaxy AI suite with Exynos 9825 Cloud-Fallback Safety
#    Enables Now Brief, Now Bar, Now Nudge, Writing/Drawing/Photo Assist, Audio Eraser,
#    Circle to Search, and Interpreter while safely routing unsupported local LLM calls to cloud.
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_COMMON_CONFIG_AI_VERSION" "20261"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_COMMON_CONFIG_AI_NUDGE_VERSION" "20263"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_GENAI_SUPPORT_OFFLINE_LANGUAGEMODEL" "FALSE"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_GENAI_SUPPORT_CLOUD_FALLBACK" "TRUE"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_COMMON_SUPPORT_AI_BRIEF" "TRUE"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_COMMON_SUPPORT_NOW_BAR" "TRUE"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_COMMON_SUPPORT_NOW_NUDGE" "TRUE"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_COMMON_SUPPORT_WRITING_ASSIST" "TRUE"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_COMMON_SUPPORT_DRAWING_ASSIST" "TRUE"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_COMMON_SUPPORT_PHOTO_ASSIST" "TRUE"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_AUDIO_SUPPORT_AUDIO_ERASER" "TRUE"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_COMMON_SUPPORT_INTERPRETER" "TRUE"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_COMMON_SUPPORT_LIVE_TRANSLATE" "TRUE"

# 3. Disable S26 Ultra hardware-exclusive flags absent on Note 10+ (d2s)
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_WIFI_SUPPORT_WIFI7" --delete
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_WIFI_SUPPORT_6GHZ" --delete
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_COMMON_SUPPORT_UWB" --delete
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_COMMON_SUPPORT_SATELLITE" --delete
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_COMMON_SUPPORT_ESIM" --delete
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_LCD_SUPPORT_LTPO" --delete

# 4. Keep high-end One UI 9 visual polish (Live Blur + Flagship animations)
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_GRAPHICS_SUPPORT_3D_SURFACE_TRANSITION_FLAG" "TRUE"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_GRAPHICS_SUPPORT_PARTIAL_BLUR" "TRUE"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_GRAPHICS_SUPPORT_CAPTURED_BLUR" "TRUE"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_COMMON_CONFIG_HIGH_END_ANIMATION" "TRUE"

# 5. Prevent Qualcomm-only system properties from interfering with Exynos 9825 RIL/audio/display
SET_PROP "system" "persist.vendor.qti.telephony.vt_cam_interface" --delete
SET_PROP "system" "ro.telephony.iwlan_operation_mode" --delete
SET_PROP "system" "persist.sys.genai.local_llm.enabled" "false"
SET_PROP "system" "ro.unica.base" "SM-S948B-OneUI9"
# SurfaceFlinger base density for Note 10+ WQHD+ MultiResolution mapping (560 / 420 / 280)
SET_PROP "vendor" "ro.sf.lcd_density" "560"

LOG_STEP_OUT
