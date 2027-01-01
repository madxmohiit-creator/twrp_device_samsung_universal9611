DEVICE_PATH := device/samsung/m31s
include $(DEVICE_PATH)/crypto_config.mk

# Dynamic partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# Display (SM-M317F is 1080x2400 Super AMOLED)
TARGET_SCREEN_WIDTH := 1080
TARGET_SCREEN_HEIGHT := 2400

# Shipping API level
PRODUCT_SHIPPING_API_LEVEL := 29

# Device-mapper CLI for recovery shell (e.g. unmapping userdata dm-* devices before formatting)
PRODUCT_PACKAGES += \
    dmctl

# Optional Samsung TEEGRIS FBEv2 + metadata encryption (enabled via workflow toggle)
ifeq ($(TW_F41_ENABLE_CRYPTO),true)
PRODUCT_PACKAGES += \
    libshim_crypto \
    libkeymaster4 \
    android.hardware.gatekeeper@1.0-service \
    android.hardware.gatekeeper@1.0-impl \
    android.hardware.keymaster@4.0-service.samsung
endif
