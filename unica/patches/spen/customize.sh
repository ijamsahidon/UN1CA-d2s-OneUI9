#
# Preserve Galaxy S26 Ultra's native One UI 9.0 S Pen stack on Note 10+ (d2s).
# Only fall back to prebuilt blobs if the donor firmware lacks AirCommand.
#
MODEL=$(echo -n "$TARGET_FIRMWARE" | cut -d "/" -f 1)
REGION=$(echo -n "$TARGET_FIRMWARE" | cut -d "/" -f 2)

if [ -d "$FW_DIR/${MODEL}_${REGION}/system/system/media/audio/pensounds" ]; then
    if [ -d "$WORK_DIR/system/system/priv-app/AirCommand" ]; then
        LOG "- Native One UI 9 S Pen stack already present from S26 Ultra donor; preserving."
        SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_FRAMEWORK_CONFIG_SPEN_GARAGE_SPEC" "type=insert, bundled=true"
        SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_FRAMEWORK_CONFIG_SPEN_VERSION" "70"
    else
        LOGW "- Donor firmware lacks AirCommand and pa3qxxx prebuilts are omitted; keeping target pensounds only."
        ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/media/audio/pensounds"
    fi
else
    LOG "- SPen support not detected in target device. Ignoring."
fi
