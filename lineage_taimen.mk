# Boot animation
TARGET_SCREEN_HEIGHT := 2880
TARGET_SCREEN_WIDTH := 1440

# Inherit some common Lineage stuff.
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

# Inherit from the common Open Source product configuration.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/aosp_base_telephony.mk)

# Inherit device specific stuff.
$(call inherit-product, device/google/taimen/device.mk)

## Device identifier. This must come after all inclusions
PRODUCT_BRAND := google
PRODUCT_DEVICE := taimen
PRODUCT_MANUFACTURER := Google
PRODUCT_MODEL := Pixel 2 XL
PRODUCT_NAME := lineage_taimen
PRODUCT_RESTRICT_VENDOR_FILES := false

PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="taimen-user 11 RP1A.201005.004.A1 6934943 release-keys" \
    BuildFingerprint=google/taimen/taimen:11/RP1A.201005.004.A1/6934943:user/release-keys \
    DeviceName=taimen

$(call inherit-product, vendor/google/taimen/taimen-vendor.mk)

# nekoOS: exclude the stock Lineage camera app (Aperture). The stock
# Google Camera port will be the only camera; the Glimpse gallery stays.
PRODUCT_NO_CAMERA := true

# nekoOS: the legacy AOSP Gallery2 (com.android.gallery3d) is dropped via
# a "Gallery2" entry in Glimpse's Soong overrides (packages/apps/Glimpse) --
# Glimpse is the only gallery. (override port: batch 2)

# nekoOS: minimal GMS bundled in-tree as AVB-verified prebuilts
# (2026-12-06 decision: nekoOS 2.0 ships baked-in minimal GMS as the
# standard configuration -- module/overlay GApps delivery is retired.
# A16 payload audit 2026-12-06: privapp allowlists complete, 0 gaps.)
include vendor/neko-gapps/gapps.mk

# nekoOS: bundled apps (browser, Google Messages, Carrier Services)
include vendor/neko-apps/neko-apps.mk

# nekoOS: font overlays for the nekoOS font selector.
# Barlow is SIL OFL 1.1 (external/google-fonts). Neko Font is the hand-drawn
# Cat-style font: PERSONAL BUILD ONLY -- remove FontNekoCatOverlay (and the
# NekoFont copy below) before producing any public build.
PRODUCT_PACKAGES += \
    FontNekoBarlowOverlay

# nekoOS: product fonts referenced by fonts_customization.xml
# (Barlow-Bold/Medium are already installed to product/fonts by the
# external/google-fonts prebuilt module; copying them again breaks kati.)
PRODUCT_COPY_FILES += \
    device/google/taimen/nekoos/fonts/Barlow-Regular.ttf:$(TARGET_COPY_OUT_PRODUCT)/fonts/Barlow-Regular.ttf \
    device/google/taimen/nekoos/fonts/Barlow-Italic.ttf:$(TARGET_COPY_OUT_PRODUCT)/fonts/Barlow-Italic.ttf \
    device/google/taimen/nekoos/fonts/Barlow-SemiBold.ttf:$(TARGET_COPY_OUT_PRODUCT)/fonts/Barlow-SemiBold.ttf \
    device/google/taimen/nekoos/fonts/Barlow-BoldItalic.ttf:$(TARGET_COPY_OUT_PRODUCT)/fonts/Barlow-BoldItalic.ttf

# nekoOS: default wallpaper (pink gradient). The PNGs live in
# device/google/taimen/nekoos/overlay AND as replacements inside
# vendor/lineage/overlay/common (the effective source, batch-9 finding).
PRODUCT_PACKAGE_OVERLAYS += device/google/taimen/nekoos/overlay

# nekoOS (build22, 2026-12-07): drop vim from the Lineage "Extra tools"
# list (vendor/lineage/config/common.mk). The MindTheGapps GmsCore
# (25.38.30, +24.5 MB vs the NikGapps payload) pushed system.img past
# the fixed 2.5 GiB physical system partition
# (BOARD_SYSTEMIMAGE_PARTITION_SIZE := 2684354560, device/google/wahoo);
# the partition size cannot grow, so a non-essential package must go.
# vim's runtime + binary (~22.8 MB) is a developer debug utility; nano
# remains as the on-device editor.
PRODUCT_PACKAGES := $(filter-out vim,$(PRODUCT_PACKAGES))
