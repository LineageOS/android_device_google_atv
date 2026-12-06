#
# Copyright (C) 2026 The Android Open Source Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

# Sets Android TV Low RAM recommended default product options. It has full
# feature set and low ram config won't be set.

# Speed profile services and wifi-service to reduce RAM and storage.
PRODUCT_SYSTEM_SERVER_COMPILER_FILTER := speed-profile

# Always preopt extracted APKs to prevent extracting out of the APK for gms
# modules.
PRODUCT_ALWAYS_PREOPT_EXTRACTED_APK := true

# Use TV specific preloaded classes for the boot classpath, determines which
# methods from the boot classpath get optimized, which class is included in
# the boot .art image, and how the corresponding DEX files are laid out.
PRODUCT_COPY_FILES += device/google/atv/products/lowram_boot_profiles/preloaded-classes:system/etc/preloaded-classes

# Use TV specific profile for the boot classpath, determines which methods
# from the boot classpath get optimized, which class is included in the boot
# .art image, and how the corresponding DEX files are laid out.
PRODUCT_DEX_PREOPT_BOOT_IMAGE_PROFILE_LOCATION := device/google/atv/products/lowram_boot_profiles/boot-image-profile.txt

# Add the system properties.
TARGET_SYSTEM_PROP += \
    build/make/target/board/go_defaults_common.prop

# Dedupe VNDK libraries with identical core variants.
TARGET_VNDK_USE_CORE_VARIANT := true

# Use the low memory allocator outside of eng builds to save RSS.
ifeq (,$(filter eng, $(TARGET_BUILD_VARIANT)))
  MALLOC_LOW_MEMORY := true
endif

# Enable Madvising of the odex and vdex files to MADV_WILLNEED.
# The size specified here is the size limit of how much of the file
# (in bytes) is madvised.
# For odex and vdex files, we limit madvising to 30MB (down from the default of
# 100MB) to alleviate pagecache pressure.
PRODUCT_PROPERTY_OVERRIDES += \
    dalvik.vm.madvise.vdexfile.size=31457280 \
    dalvik.vm.madvise.odexfile.size=31457280

# Overlay for lowram
PRODUCT_PACKAGES += TvLowRamOverlay

ifneq ($(PRODUCT_SUPPORTS_CAMERA),false)
# Use lazy cameraserver. The device should also enable lazy camera HAL by adding
# lazy camera HAL and settings PRODUCT_PROPERTY_OVERRIDES += ro.camera.enableLazyHal=true.
ifeq ($(RELEASE_LAZY_CAMERASERVER),true)
PRODUCT_USE_LAZY_CAMERASERVER := true
endif
endif

# Tune broadcast-receiver. Allow devices to override
PRODUCT_SYSTEM_DEFAULT_PROPERTIES += \
    persist.sys.activity_manager_native_boot.bcast_max_running_process_queues?=2 \
    persist.sys.activity_manager_native_boot.bcast_max_running_active_broadcasts?=4 \
    persist.sys.activity_manager_native_boot.bcast_max_core_running_blocking_broadcasts?=4 \
    persist.sys.activity_manager_native_boot.bcast_max_core_running_non_blocking_broadcasts?=8 \
    persist.sys.activity_manager_native_boot.bcast_max_pending_broadcasts?=64 \
    persist.sys.activity_manager_native_boot.bcast_max_history_complete_size?=32 \
    persist.sys.activity_manager_native_boot.bcast_max_history_summary_size?=64

# Tune dex2oat for 4 cores devices. Allow devices to override
PRODUCT_SYSTEM_DEFAULT_PROPERTIES += \
    dalvik.vm.dex2oat-cpu-set?=3 \
    dalvik.vm.dex2oat-threads?=1 \
    dalvik.vm.boot-dex2oat-cpu-set?=0,1,2,3 \
    dalvik.vm.boot-dex2oat-threads?=4 \
    dalvik.vm.restore-dex2oat-cpu-set?=1,2,3 \
    dalvik.vm.restore-dex2oat-threads?=3 \
    dalvik.vm.background-dex2oat-cpu-set?=3 \
    dalvik.vm.background-dex2oat-threads?=1
