# OneSpot OS for Redmi Note 10 Pro / Pro Max (`sweet` / `sweetin`)

A clean, fast, Material You-driven custom Android 17 ROM focused on fluid motion, cohesive built-in apps, and daily-driver polish.

## Download
- **Latest Release:** [`OneSpot_OS_sweet-17.0-20261223-0906.zip`](https://drive.google.com/file/d/1lTCkxxoxVB5iJa8dDHA9Y7DSJbTvG4Sq/view?usp=drivesdk) (`2.8 GB`)
- **SHA-256:** `7bdb66c28f227535c6d37d6715261443f687fc825124e5d39845bf12635c3cb6`
- **Release Page:** [GitHub Releases (`v2026.12.23`)](https://github.com/vaibhavsharma8699-byte/sweet-pixelos-rom/releases/tag/v2026.12.23)

## Features
- **OneSpot Search & System Integration (`android_packages_apps_OneSpot`):** Built-in Material You Spotlight launcher with privileged system APIs, power-button launch support, and stock app open/close animation responsiveness.
- **OneSpotDialer (`OneSpotDialer`):** Clean Material You Dialer + Recents/Contacts paired with a minimal Incoming & Active Call UI (`v292` / `3.22.11`), automatic default dialer role, unified green icon, and fixed ultrasound proximity & auto-speaker lock ownership.
- **OneSpotMessages (`OneSpotMessages`):** Offline-first Material You SMS/Messaging app (zero `INTERNET` permission).
- **Customized Lawnchair (`Lawnchair` + `platform_frameworks_libs_systemui`):** Opaque app drawer by default, hidden redundant launcher icon, tuned launch curves, and app-drawer minimize motion that dives cleanly into the dock/QSB area.
- **Ultra-Light Non-Newtonian Fluid System Animations:** Tuned shear-thinning springs and curves paired with `SkiaGL` UI rendering, ANGLE 3D game routing, `uclamp` PowerHAL hints, and reduced blur overhead for smooth 120Hz performance on Snapdragon 732G / Adreno 618.
- **Expressive OLED Bootanimation (`android_vendor_sweet-custom`):** 3-part Material You OLED bootanimation (`60fps`).
- **MIUS Ultrasound Proximity Fix:** Audio HAL extension restoring `Xiaomi Proximity` near/far sensing during calls.
- **Camera:** Stock MIUI Camera integration (`108MP` / ultrawide / macro).

## Repositories
- **ROM Hub, Docs & Patches:** [`sweet-pixelos-rom`](https://github.com/vaibhavsharma8699-byte/sweet-pixelos-rom) *(includes 31 exported patches under [`patches/`](patches/) for the base OS, device, kernel, Settings, and audio HAL trees)*
- **Core Apps:** [`OneSpotDialer`](https://github.com/vaibhavsharma8699-byte/OneSpotDialer) · [`OneSpotMessages`](https://github.com/vaibhavsharma8699-byte/OneSpotMessages) · [`Lawnchair`](https://github.com/vaibhavsharma8699-byte/Lawnchair) · [`platform_frameworks_libs_systemui`](https://github.com/vaibhavsharma8699-byte/platform_frameworks_libs_systemui) · [`android_packages_apps_OneSpot`](https://github.com/vaibhavsharma8699-byte/android_packages_apps_OneSpot)
- **Vendor & Prebuilts:** [`android_vendor_sweet-custom`](https://github.com/vaibhavsharma8699-byte/android_vendor_sweet-custom) · [`android_packages_apps_OneSpotDialer`](https://github.com/vaibhavsharma8699-byte/android_packages_apps_OneSpotDialer) · [`android_packages_apps_OneSpotMessages`](https://github.com/vaibhavsharma8699-byte/android_packages_apps_OneSpotMessages) · [`android_packages_apps_Lawnchair`](https://github.com/vaibhavsharma8699-byte/android_packages_apps_Lawnchair)

## Building From Source

### 1. Prepare a POSIX (`ext4`) Workspace *(Optional — only needed on `exFAT` drives)*
```bash
./scripts/setup_ssd_ext4.sh
```

### 2. Build the Custom Apps
```bash
./scripts/install_android_sdk.sh
./scripts/build_apps.sh
```

### 3. Sync Base Sources, Apply Patches & Build
```bash
./scripts/sync_and_build.sh
```
*(All framework, device, kernel, Settings, and audio HAL changes are included as `git format-patch` series in [`patches/`](patches/).)*

## Flashing (`sweet` / `sweetin`)
1. Unlock your bootloader and ensure you are on the latest **MIUI 14 firmware** for `sweet` / `sweetin`.
2. Boot **OrangeFox Recovery** (`OrangeFox-R12.0_2-sweet` or newer).
3. If coming from another ROM, wipe Dalvik / Cache / Metadata / Data and **Format Data** (`yes`).
4. Flash or `adb sideload OneSpot_OS_sweet-17.0-20261223-0906.zip`.
5. Reboot System.

## Base & Credits
OneSpot OS is built on top of the incredible work of the open-source Android community:
- **Base OS & Device Trees:** [PixelOS](https://github.com/PixelOS-AOSP) (`seventeen` / Android 17 QPR2) & [PixelOS-Devices](https://github.com/PixelOS-Devices) (`sweet` / `sm6150-common` / kernel)
- **Audio HAL & Platform Heritage:** [LineageOS](https://github.com/LineageOS) (`android_hardware_qcom_audio`)
- **Vendor Blobs, MIUI Camera & Dolby:** [NoPrincessHere](https://gitlab.com/NoPrincessHere)
- **Launcher Base:** [Lawnchair](https://github.com/LawnchairLauncher/lawnchair) & `platform_frameworks_libs_systemui`
- **Dialer Base:** [Moncada25 / fun-phone](https://github.com/Moncada25/fun-phone) (GPL-3.0-or-later)
- **Messages Base:** [itsluminous / ClearSMS](https://github.com/itsluminous/ClearSMS)
- **Community:** AOSP, Qualcomm CAF, Xiaomi `sm6150` / `sweet` maintainers, and testers.

*(Known note: Play Integrity passing is currently tracked separately.)*
