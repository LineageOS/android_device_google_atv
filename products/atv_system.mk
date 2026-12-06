#
# Copyright (C) 2020 The Android Open Source Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#
# This makefile contains the system partition contents for
# a generic TV device.

# Release Configuration map
PRODUCT_RELEASE_CONFIG_MAPS += $(wildcard vendor/google_shared/tv/release/release_config_map.textproto)
PRODUCT_RELEASE_CONFIG_MAPS += $(wildcard vendor/google_shared/tv/release/gms_mainline/required/release_config_map.textproto)

$(call inherit-product, $(SRC_TARGET_DIR)/product/media_system.mk)

$(call inherit-product-if-exists, frameworks/base/data/fonts/fonts.mk)
$(call inherit-product-if-exists, external/gf-fonts/dancingscript/fonts.mk)
$(call inherit-product-if-exists, external/gf-fonts/carroisgothicsc/fonts.mk)
$(call inherit-product-if-exists, external/gf-fonts/comingsoon/fonts.mk)
$(call inherit-product-if-exists, external/gf-fonts/cutivemono/fonts.mk)
$(call inherit-product-if-exists, external/noto-fonts/fonts.mk)
$(call inherit-product-if-exists, external/roboto-fonts/fonts.mk)
$(call inherit-product-if-exists, external/hyphenation-patterns/patterns.mk)
$(call inherit-product-if-exists, frameworks/base/data/keyboards/keyboards.mk)
$(call inherit-product-if-exists, frameworks/webview/chromium/chromium.mk)

PRODUCT_IS_ATV := true

PRODUCT_PACKAGES += \
    TvProvider

# PRODUCT_SUPPORTS_TUNER: Whether the product hardware tuner. When 'false',
# we drop mediatuner, which saves ~4 MiB of RAM. When 'true', the tuner HAL
# should be implemented in vendor partition and android.hardware.tv.tuner
# permission should be installed.
#
# Defaults to true to mimic legacy behaviour.
PRODUCT_SUPPORTS_TUNER ?= true
ifeq ($(PRODUCT_SUPPORTS_TUNER),true)
    PRODUCT_PACKAGES += libmedia_tv_tuner
endif

# From build/target/product/core.mk
PRODUCT_PACKAGES += \
    BasicDreams \
    CalendarProvider \
    CaptivePortalLogin \
    CertInstaller \
    ExternalStorageProvider \
    FusedLocation \
    InputDevices \
    KeyChain \
    librs_jni \
    PacProcessor \
    ProxyHandler \
    SharedStorageBackup \
    screenrecord \
    UserDictionaryProvider \
    VpnDialogs \
    MtpService \
    com.android.media.tv.remoteprovider

# Use TV PackageInstaller
PRODUCT_PACKAGES += \
    PackageInstaller_tv

# Device owner provisioning for devices defining device_admin
PRODUCT_PACKAGES += \
    ManagedProvisioning

# PRODUCT_USE_LAZY_CAMERASERVER: Whether the product uses lazy cameraserver.
# Defaults to false to allow lazy cameraserver to be set optionally.
PRODUCT_USE_LAZY_CAMERASERVER ?= false

# PRODUCT_SUPPORTS_CAMERA: Whether the product supports cameras at all
# (built-in or external USB camera). When 'false', we drop cameraserver, which
# saves ~3 MiB of RAM. When 'true', additional settings are required for
# external webcams to work, see "External USB Cameras" documentation.
#
# Aussme 'true' if no one sets 'false'.
ifneq ($(PRODUCT_SUPPORTS_CAMERA),false)
    PRODUCT_PACKAGES += cameraserver
    PRODUCT_PACKAGES += CameraExtensionsProxy

    # Enable lazy cameraserver to start cameraserver only when a USB camera is detected
    ifeq ($(RELEASE_LAZY_CAMERASERVER),true)
      ifeq ($(PRODUCT_USE_LAZY_CAMERASERVER),true)
        TARGET_LAZY_CAMERASERVER := true
      endif
    endif
else
    # When cameraserver is not included, we need to configure Camera API to not
    # connect to it.
    PRODUCT_PROPERTY_OVERRIDES += config.disable_cameraservice=true
endif

# Enable frame-exact AV sync
PRODUCT_PROPERTY_OVERRIDES += \
    persist.sys.media.avsync=true

# Update Display.getDeviceProductInfo() on hotplug
PRODUCT_PROPERTY_OVERRIDES += \
    ro.surface_flinger.update_device_product_info_on_hotplug_reconnect=1

PRODUCT_COPY_FILES += \
    device/google/atv/permissions/tv_core_hardware.xml:system/etc/permissions/tv_core_hardware.xml

PRODUCT_PACKAGES += framework-audio_effects.xml

# Allowlist for system packages included in atv_system.mk
PRODUCT_PACKAGES += preinstalled-packages-atv-system.xml

$(call soong_config_set,system_services,without_hal,vibrator)
$(call soong_config_set,google_tv,using_tv_gki,true)
$(call soong_config_set_bool,google_tv,is_tv_device,true)
$(call soong_config_set,emoji_fonts,emoji_font_type,COLRv1)

# TV IO Watchdog Daemon
PRODUCT_PACKAGES += iowatchdogd

# SELinux policies for IO Watchdog
PRODUCT_PUBLIC_SEPOLICY_DIRS += packages/services/Car/cpp/watchdog/ioserver/sepolicy/public
PRODUCT_PRIVATE_SEPOLICY_DIRS += packages/services/Car/cpp/watchdog/ioserver/sepolicy/private

# Opt out optional system services
PRODUCT_SYSTEM_PROPERTIES += \
    config.disable_systemtextclassifier=true \
    ro.system_settings.service.adservices_enabled=false \
    ro.system_settings.service.backgound_install_control_enabled=false \
    ro.system_settings.service.odp_enabled=false
