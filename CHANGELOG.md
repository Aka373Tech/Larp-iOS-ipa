# Changelog

## Larp — 1.0.31 (306)

- Merged Lara F2 upstream `389e7ee` / v1.1.3: h12 null guards/fallback, MTE read-only safe self-test and the v1.1.2 asset fix.

## Larp — 1.0.31 (305)

- Merged Lara F2 upstream `f4b4fc7` / v1.1.2 hotfix, including MTE auto-resume/init-timeout handling, the beta-hybrid Terminus gate, wide-VA sandbox support and dirtyZero 27 fixes.
- Preserved Larp branding, customization UI and the Triple Drop icon shape.

## Larp — 1.0.31 (302)

- Added the new Triple Drop icon mask, with a smoother symmetric silhouette inspired by the supplied reference.

## Larp — 1.0.31 (301)

- Updated to Lara F2 upstream main `c204351` / v1.1.0a, including the latest exploit/runtime, Terminus templates, offset handling, Tweak Loader and System Tweaks.
- Retained Larp customization modules and applied the supplied dirtyZero empty-section/iOS 27.9 support fix.

## Larp — 1.0.31 (300)

- Applied the supplied dirtyzero-empty-fix.patch: refreshed the supported-version metadata, changed saved catalog storage to tweakArrayV2 and counted only visible entries.
- Incorporated main c204351’s dirtyZero empty-section filtering while retaining the patch’s shared support predicate.
- Runtime baseline remains the upstream main revision noted above; the exploit/runtime update is included in build 301.

## Larp — 1.0.31 (299)

- Added experimental Icon Shapes under Tweaks → Larp: circle and heart masks on loaded SBIconImageView artwork. Labels and badges are not masked.
- Restore returns the original layer masks and preserves masks installed by other customizations after Apply. No icon files or app bundles are modified; no refresh timer or runtime hooks are added. Newly created views may need reapplication. Device verification pending.

## Larp — 1.0.31 (298)

- iPad Dock was confirmed working on-device in build 297. Moved its entry to Tweaks → Larp and removed its old duplicate routes.
- Removed Enable Gravity and Enable Tilt & Shake; kept Arm Shake Toggle and Restore Icons.
- Added an HH:mm:ss preset, native one-second status clock refresh for formats containing seconds, saved format preference and original-format restoration. Applying again replaces the prior timer. Formats without seconds use the native minute refresh. Device verification of seconds is pending.

## Larp — 1.0.31 (297)

- The device log confirms scene resolution succeeds but the convenience Dock creator declines. The 24A446 creator checks device idiom independently of the existing feature gates.
- Added a validated native construction and registration fallback matching the firmware’s initializer, Home Screen configuration, trait refresh and weak controller collection. Keeps the new controller owned until session persistence succeeds. Device verification pending.

## Larp — 1.0.31 (296)

- Added an iPad Dock compatibility route for 24A446: select the connected main-display SpringBoard scene, resolve its abstract delegate context, and use the Home Screen controller’s current Dock creator. Apply and restoration use the same scene resolver.
- Retained prerequisite checks and existing capability/transport logic. Device verification pending.

## Larp — 1.0.31 (295)

- Restored the terminal button beside Settings on the main screen. It opens the original Logs view with live updates, copy, share and clear controls.

## Larp — 1.0.31 (294)

- Removed Glass Tint, including its blur-only mode, settings, native adapter and dedicated tests, at the tester’s request.
- Other customizations and upstream implementations are preserved. Respring clears effects left in memory by previous builds.

## Larp — 1.0.31 (293)

- Addressed the build-292 crash report: Foundation terminated SpringBoard while evaluating a function expression during glass selection.
- Removed all expression-based selection from the native Glass Tint adapter, replacing it with ordinary class checks. Foundation security settings are unchanged.
- Added coverage for inherited view types, nil/legacy backgrounds and non-glass effect exclusion. Device retest pending.

## Larp — 1.0.31 (292)

- Build 291 was reported to return success without visible changes. IPSW 24A446 metadata confirms Dock/folders use newer UIView glass backgrounds in addition to legacy material recipes.
- Replaced the Glass Tint UI backend with a native glass-view adapter using UIGlassEffect tintColor and UIBlurEffect, rather than editing old recipe names.
- Added weak native refresh, original-background restoration, per-area target receipts and an explicit failure when no compatible targets are found.
- Selected panels must exist before Apply; recreated panels may need reapplication. Legacy material-only surfaces are not advertised as changed. Device verification pending.

## Larp — 1.0.31 (291)

- Added Glass Tint under Tweaks → Larp, with saved color, tint strength, blur and area selection.
- Added Blur only: zero tint with a configurable blur radius.
- Added system-style restore for Dock, folders, Control Center and notification materials. Unrelated recipe preferences are preserved.
- Reuses the unchanged upstream material engine; iOS 27 visual compatibility needs device testing.
- Hid the older file-based material-color menu to avoid duplicate appearance controls.

## Larp — 1.0.31 (290)

- Updated the baseline to Lara F2 v1.0.31 (`235cc70`).
- Exposed the upstream Drag Coefficient once under Tweaks → Larp, with a percentage display and stock restore.
- Hid NiceBar Lite. Hid duplicate Gravity Lite, Fluidity and SpringBoard Tools entries, plus broken Cylinder/DarkBoard navigation.
- Preserved Larp Anime Clock, Dynamic Island glow, Gravity and full-screen snow; Behind icons remains removed.
- Retained upstream lifecycle/profile handling unchanged. Combined on-device verification pending.

## Larp — 1.0.27 (289)

- Removed Behind icons control, saved-setting binding and native placement branch at the user's request. Snow always renders over Home Screen icons.
- Retained full-screen spawning, top-edge mode, density, size, speed and removal.

## Larp — 1.0.27 (288)

- Build 287 snow was confirmed visible on-device. Added Fill whole screen, enabled by default, to spawn flakes throughout the visible height instead of waiting for top-edge particles to descend.
- Reduced lifetime opacity fading so older particles remain more visible lower on the screen.
- Retained particle budget, placement control and removal. New full-screen mode needs device verification.

## Larp — 1.0.27 (287)

- Changed snow placement after a report that build 286 applied successfully but was invisible.
- Defaults to a decorative layer above Home Screen content. Optional Behind icons inserts immediately below the page-scroll container instead of beneath every background layer.
- Aligned emitter start time with its parent layer and verified attachment/cell count after apply. Device visibility retest pending.

## Larp — 1.0.27 (286)

- Added Home Screen snow with density, size and fall-speed controls and removal.
- Uses a decorative Core Animation sublayer beneath native Home Screen content, with a bounded particle count and procedural texture. No polling timer or touch overlay.
- On-device visibility, layer placement and interaction checks are pending.

## Larp — 1.0.27 (285)

- Removed the cosmetic Dynamic Island glow build-string restriction to 24A446.
- Kept native-class checks, main-thread checks, parameter verification and restoration. No upstream runtime changes.
- iOS 27.2.1 testing is pending.

## Larp — 1.0.27 (284)

- Fixed packaging: removed AppleDouble entries that SideStore could misidentify as an app bundle (`._lara.app`).
- Renamed the product and executable to Larp; the only application is `Payload/Larp.app`.
- Added archive structure and executable-permission checks.

## Larp — 1.0.27 (283)

- Centered the native glow with a zero shadow offset, held during system shadow animations. The previous intensity-only fix did not resolve the reported bottom-heavy glow.
- Added shadow-offset verification and restoration, including compatibility with saved sessions from earlier builds.
- On-device verification is pending; native shadow shape and ancestor clipping are still controlled by iOS.

## Larp — 1.0.27 (282)

- Rebased customizations onto Lara F2 v1.0.27.
- Added character-clock size control (60–160%) and optional tint with preserved shading and transparency.
- Added optional HH:mm:ss display with automatic screen-width fitting.
- Changed glow intensity from additive to absolute to prevent changing system shadow strength from accumulating with the selected glow. On-device retest pending.
- Retained animated/static clock modes and stock-clock restoration.
- Retained native Dynamic Island glow and Gravity with shake activation and animated return.
- Renamed the app Larp, changed its icon and bundle identifier.
- Removed diagnostic screens, shareable debug reports and prototype/version labels from the interface.
- Organized cosmetic source modules, removed superseded code, refreshed build packaging and publication documentation.

Status-bar coloring remains experimental and SpringBoard-only. Final device verification is pending for the combined release and the new clock controls.
