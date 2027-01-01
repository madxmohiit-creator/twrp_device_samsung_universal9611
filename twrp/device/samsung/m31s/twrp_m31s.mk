# Inherit base AOSP telephony product
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)

# Inherit TWRP configuration
$(call inherit-product, vendor/twrp/config/common.mk)

# Inherit device configuration
$(call inherit-product, device/samsung/m31s/device.mk)

PRODUCT_DEVICE := m31s
PRODUCT_NAME := twrp_m31s
PRODUCT_BRAND := samsung
PRODUCT_MODEL := SM-M317F
PRODUCT_MANUFACTURER := samsung
PRODUCT_GMS_CLIENTID_BASE := android-samsung-ss

PRODUCT_BUILD_PROP_OVERRIDES += \
    PRIVATE_BUILD_DESC="m31snsxx-user 12 SP1A.210812.016 M317FXXU3DWB3 release-keys"

BUILD_FINGERPRINT := samsung/m31snsxx/m31s:12/SP1A.210812.016/M317FXXU3DWB3:user/release-keys
