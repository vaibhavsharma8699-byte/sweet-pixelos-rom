# OneSpot OS — Release Notes & Build Status

**Device:** Xiaomi Redmi Note 10 Pro / Pro Max (`sweet` / `sweetin`)  
**Release:** `v2026.12.23` (`OneSpot_OS_sweet-17.0-20261223-0906.zip`)  
**Base:** Android 17 QPR2 (PixelOS `seventeen` base, signed with private `releasekey`)  
**Status:** Verified boot, sideload (`Total xfer: 0.99x`), non-Newtonian fluid animations, Lawnchair app-drawer minimize motion, and MIUS + `OneSpotDialer` call proximity (`v292`). Play Integrity is tracked separately.

---

## Download

- **ROM Package:** [`OneSpot_OS_sweet-17.0-20261223-0906.zip`](https://drive.google.com/file/d/1lTCkxxoxVB5iJa8dDHA9Y7DSJbTvG4Sq/view?usp=drivesdk) (`2.8 GB`)
- **SHA-256:** `7bdb66c28f227535c6d37d6715261443f687fc825124e5d39845bf12635c3cb6`

---

## Highlights (`2026-12-23`)

1. **System-Wide Non-Newtonian Fluid Animations:**
   - Removed invalid `android:hasRoundedCorners` overlay attributes across `task_*.xml` and verified `framework-res__custom_sweet__auto_generated_rro_vendor.apk` (14 `anim` and 5 `interpolator` entries).
   - Tuned shear-thinning fluid springs and curves across `frameworks/base`, `platform_frameworks_libs_systemui`, and `Lawnchair`.
   - Added app-drawer minimize motion (`LauncherSwipeHandlerV2.createAppDrawerHomeAnimationFactory`) keeping non-workspace apps opaque until `0.68f` progress and diving into the bottom dock/QSB rect (`0.68f -> 0.95f` fade).
2. **MIUS Ultrasound Proximity + `OneSpotDialer` `v292` (`3.22.11`):**
   - Added MIUS ultrasound proximity HAL extension (`9645092`) verified live on device (`Xiaomi Proximity` `0.00` near / `5.00` far transitions).
   - Resolved dual `ProximitySensorManager` ownership conflicts and `FLAG_KEEP_SCREEN_ON` in `OneSpotDialer`.
3. **UX Polish & Expressive Material You Bootanimation:**
   - V2 Expressive 3-part Material You OLED bootanimation (`60fps`).
   - Snappy stock app open/close animations restored, automatic default dialer role, unified green dialer icon, redundant Lawnchair icon hidden, opaque app drawer default, swipe-down OneSpot disabled by default with power-button launch enabled.

---

## Component Commits (`HEAD`)

| Component | Commit | Summary |
|---|---|---|
| `OneSpotDialer` | `f9cc3bb` | Fix call proximity lock ownership and auto-speaker stability (`v292`) |
| `OneSpotMessages` | `e5d7846` | Phase 6.5 complete |
| `Lawnchair` | `59ff27a` | Non-Newtonian launch curves & app-drawer minimize motion |
| `platform_frameworks_libs_systemui` | `e48c61b` | Tune shear-thinning emphasized interpolator |
| `hardware/qcom-caf/sm8150/audio` *(patch)* | `9645092` | Add MIUS ultrasound proximity extension for `sweet` |
| `device/xiaomi/sweet` *(patch)* | `d56fb77` | Add ultra-light non-Newtonian fluid system animations |
| `device/xiaomi/sm6150-common` *(patch)* | `0325068` | UX polish, default dialer / power-OneSpot, opaque drawer & proximity fixes |
| `kernel/xiaomi/sm6150` *(patch)* | `2eb3bc465` | Phase 5 complete |
| `frameworks/base` *(patch)* | `a492fe278` | Tune non-Newtonian shear-thinning fluid springs & curves |
| `packages/apps/Settings` *(patch)* | `6089e50` | PlayIntegrity auto-activate & background canary PIF sync |
| `android_vendor_sweet-custom` | `d70d972` | V2 Expressive 3-part Material You OLED bootanimation (`60fps`) |
| `android_packages_apps_OneSpot` | `82bba85` | UX polish, stock open/close anims, default dialer / power-OneSpot |
| `android_packages_apps_OneSpotDialer` | `3746c2d` | Update prebuilt APK to `v292` (`3.22.11`) |
| `android_packages_apps_OneSpotMessages` | `3d15dd9` | Phase 6.5 complete |
| `android_packages_apps_Lawnchair` | `991a46d` | Update prebuilt APK with fluid & drawer-minimize animations |

---

## Verification

- `OneSpotDialer`: `:app:testCommunityDebugUnitTest` (310/310 passed) + `:app:assembleCommunityRelease` (`v292` / `3.22.11`).
- `Lawnchair`: built `Lawnchair.16.Dev.(390ba42).github.release.apk` (`18M`).
- OTA package: `OneSpot_OS_sweet-17.0-20261223-0906.zip`, VINTF `COMPATIBLE`, sideload verified on device (`Total xfer: 0.99x`).

---

## Base & Credits
Built with thanks to **PixelOS** (`PixelOS-AOSP`, `PixelOS-Devices`) as the Android 17 QPR2 base, **LineageOS**, **NoPrincessHere**, **Lawnchair**, **Moncada25 (`fun-phone`)**, **itsluminous (`ClearSMS`)**, **AOSP**, **Qualcomm CAF**, and the Xiaomi `sweet` / `sm6150` developer community.
