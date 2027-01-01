# Inherit base AOSP telephony product
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)

# Inherit TWRP configuration
$(call inherit-product, vendor/twrp/config/common.mk)

# Inherit device configuration
$(call inherit-product, device/samsung/a51/device.mk)

PRODUCT_DEVICE := a51
PRODUCT_NAME := twrp_a51
PRODUCT_BRAND := samsung
PRODUCT_MODEL := SM-A515F
PRODUCT_MANUFACTURER := samsung
PRODUCT_GMS_CLIENTID_BASE := android-samsung-ss

PRODUCT_BUILD_PROP_OVERRIDES += \
    PRIVATE_BUILD_DESC="a51nsxx-user 12 SP1A.210812.016 A515FXXU5FVG3 release-keys"

BUILD_FINGERPRINT := samsung/a51nsxx/a51:12/SP1A.210812.016/A515FXXU5FVG3:user/release-keys
