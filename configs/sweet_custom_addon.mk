# Custom ROM Additions for Redmi Note 10 Pro Max (sweet / sweetin)

# Core Custom System Apps
PRODUCT_PACKAGES += \
    OneSpot \
    DotDialer \
    DotMessages

# Play Integrity & Private Release Signing (vendor/lineage-priv/ triggers release-keys tag)
SPOOF_FIRST_API_LEVEL_32 := true
PRODUCT_DEFAULT_DEV_CERTIFICATE := vendor/lineage-priv/keys/releasekey

# Snapdragon 732G (Adreno 618) Smooth & Lightweight 120Hz Animation Tuning
# Keeps GPU-heavy real-time window blurs off so 120Hz transitions stay zero-jank
PRODUCT_SYSTEM_EXT_PROPERTIES += \
    ro.surface_flinger.supports_background_blur=0 \
    persist.sys.sf.disable_blurs=true \
    debug.hwui.use_hint_manager=true \
    debug.sf.enable_adpf_cpu_hint=true \
    ro.config.max_starting_bg=8

# Default smooth 120Hz refresh rate & crisp transition scales
PRODUCT_PRODUCT_PROPERTIES += \
    persist.sys.peak_refresh_rate=120.0 \
    persist.sys.min_refresh_rate=60.0
