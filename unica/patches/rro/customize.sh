if [[ -d "$SRC_DIR/target/$TARGET_CODENAME/overlay" ]]; then
    FW_RRO_APK="$(find "$WORK_DIR/product/overlay" -maxdepth 1 -type f -name 'framework-res__*__auto_generated_rro_product.apk' | head -n 1)"
    if [[ -n "$FW_RRO_APK" ]]; then
        FW_RRO_REL="overlay/$(basename "$FW_RRO_APK")"
        DECODE_APK "product" "$FW_RRO_REL"

        LOG "- Applying stock overlay configs to $FW_RRO_REL"
        rm -rf "$APKTOOL_DIR/product/$FW_RRO_REL/res"
        cp -a --preserve=all \
            "$SRC_DIR/target/$TARGET_CODENAME/overlay" \
            "$APKTOOL_DIR/product/$FW_RRO_REL/res"
    fi
fi

SYSUI_RRO_APK="$(find "$WORK_DIR/product/overlay" -maxdepth 1 -type f -name 'SystemUI__*__auto_generated_rro_product.apk' | head -n 1)"
if [[ -n "$SYSUI_RRO_APK" ]]; then
    SYSUI_RRO_REL="overlay/$(basename "$SYSUI_RRO_APK")"
    DECODE_APK "product" "$SYSUI_RRO_REL"
    [ -f "$APKTOOL_DIR/product/$SYSUI_RRO_REL/res/values/bools.xml" ] && \
        sed -i -e "/config_enableDisplayCutoutProtection/d" -e "/config_enableRoundedCorner/d" \
            "$APKTOOL_DIR/product/$SYSUI_RRO_REL/res/values/bools.xml"
    rm -f "$APKTOOL_DIR/product/$SYSUI_RRO_REL/res/values/dimens.xml" \
        "$APKTOOL_DIR/product/$SYSUI_RRO_REL/res/values/public.xml" \
        "$APKTOOL_DIR/product/$SYSUI_RRO_REL/res/drawable/rounded.xml"
fi