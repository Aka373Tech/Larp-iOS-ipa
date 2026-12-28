//
//  TweaksView.swift
//  lara
//
//  Created by lunginspector on 5/3/26.
//

import SwiftUI

struct TweaksView: View {
    @ObservedObject var mgr: laramgr

    var body: some View {
        NavigationStack {
            List {
                Section(header: HeaderLabel(text: "Appearance", icon: "paintbrush")) {
                    tweak("sparkles", .indigo, "Effects & Customization", "Snow, gravity, island glow, colors",
                          locked: !mgr.rcready) { RemoteView(mgr: mgr) }
                    tweak("app.dashed", .blue, "Icon Shapes", "Shape and corners of app icons",
                          locked: !mgr.rcready) { IconShapesView(mgr: mgr) }
                    tweak("drop.fill", .cyan, "Liquid Glass", "Glassy system interface",
                          locked: !mgr.vfsready) { LiquidGlassView() }
                    tweak("dock.rectangle", .teal, "iPad Dock", "More icons in the dock",
                          locked: !mgr.rcready) { FloatingDockView(mgr: mgr) }
                    tweak("hand.draw", .mint, "Drag Coefficient", "Icon drag physics",
                          locked: !mgr.rcready) { DragCoefficientView(mgr: mgr) }
                    tweak("textformat", .pink, "Font Overwrite", "Replace the system font",
                          locked: !mgr.vfsready) { FontPicker(mgr: mgr) }
                    tweak("paintpalette.fill", .orange, "SystemColor Patcher", "Recolor system colors",
                          locked: !mgr.sbxready || !mgr.vfsready) { SystemColor(mgr: mgr) }
                }

                Section(header: HeaderLabel(text: "Lock Screen", icon: "lock")) {
                    tweak("lock.rectangle.stack.fill", .gray, "Passcode Theme", "Custom passcode screen",
                          locked: !mgr.sbxready) { PasscodeView(mgr: mgr) }
                }

                Section(header: HeaderLabel(text: "Apps", icon: "app")) {
                    tweak("rectangle.on.rectangle", .blue, "Card Overwrite", "Replace app cards",
                          locked: !mgr.vfsready) { CardView() }
                    tweak("lock.open.fill", .green, "App Decrypt", "Decrypt apps (for devs)",
                          locked: !mgr.sbxready) { DecryptView() }
                    tweak("app.badge", .purple, "3 App Bypass", "Bypass the 3-app limit",
                          locked: !mgr.sbxready) { AppsView() }
                    tweak("checkmark.shield.fill", .green, "Unblacklist", "Re-enable blacklisted apps",
                          locked: !mgr.sbxready) { WhitelistView() }
                    tweak("bolt.fill", .yellow, "JIT Enabler", "Faster app launches",
                          locked: !mgr.sbxready) { JitView() }
                    tweak("camera.fill", .gray, "Camera Tweaks", "Hidden camera switches",
                          locked: !mgr.sbxready && !mgr.vfsready) { CameraTweaksView(mgr: mgr) }
                }

                Section(header: HeaderLabel(text: "User Interface", icon: "eye")) {
                    tweak("wand.and.rays", .indigo, "Animation Tweaks", "System animation switches",
                          locked: !mgr.sbxready && !mgr.vfsready) { AnimationTweaksView(mgr: mgr) }
                    tweak("number", .teal, "dirtyZero", "MobileGestalt-free tweaks",
                          locked: !mgr.vfsready) { dirtyZeroView() }
                    tweak("eye.fill", .blue, "Show Hidden Icons", "Reveal hidden system icons",
                          locked: !mgr.sbxready && !mgr.vfsready) { ShowHiddenIconsView(mgr: mgr) }
                    tweak("cpu", .gray, "MobileGestalt", "Device capability flags",
                          locked: !mgr.sbxready) { GestaltView(mgr: mgr) }
                }

                Section(header: HeaderLabel(text: "System", icon: "gear")) {
                    tweak("gearshape.2.fill", .gray, "System Tweaks", "Hidden SpringBoard switches",
                          locked: !mgr.sbxready && !mgr.vfsready) { SystemTweaksView(mgr: mgr) }
                    tweak("flag.fill", .red, "Flag Flipper", "Experimental feature flags",
                          locked: !mgr.sbxready && !mgr.vfsready) { FeatureFlagsView(mgr: mgr) }
                    tweak("trash.fill", .orange, "VarClean", "Clean /var leftovers",
                          locked: !mgr.sbxready) { VarCleanView() }
                    tweak("doc.badge.gearshape", .brown, "Custom Overwrite", "Overwrite any file",
                          locked: !mgr.vfsready) { CustomView(mgr: mgr) }
                    tweak("arrow.triangle.2.circlepath", .blue, "OTA Updates", "Manage software updates",
                          locked: false) { OTAView(mgr: mgr) }
                    tweak("hourglass", .indigo, "Screen Time", "Screen Time controls",
                          locked: false) { ScreenTimeView(mgr: mgr) }
                }

                Section(header: HeaderLabel(text: "Cyanide Ports", icon: "shippingbox")) {
                    tweak("house.fill", .blue, "Home / SpringBoard / Lock Screen", "Home, SpringBoard, Lock Screen",
                          locked: !mgr.dsready) { CyanideHomeTweaksView(mgr: mgr) }
                    tweak("paintbrush.fill", .pink, "Status / Theming / System", "Status bar, theming, system",
                          locked: !mgr.dsready) { CyanideStatusHubView(mgr: mgr) }
                    tweak("wrench.and.screwdriver.fill", .gray, "Tools & JS Tweaks", "Tools and JS tweaks",
                          locked: !mgr.dsready) { CyanideToolsView() }
                }

                Section(header: HeaderLabel(text: "More", icon: "ellipsis.circle")) {
                    tweak("puzzlepiece.extension.fill", .green, "Tweak Loader", "Load Lara tweaks",
                          locked: false) { LaraLoaderScreen() }
                    tweak("hammer.fill", .gray, "Extra Tools", "ASLR, tokens, process crasher",
                          locked: false) { ToolsView() }
                }
            }
            .disabled(!mgr.dsready)
            .navigationTitle("Tweaks")
        }
    }

    /// One tweak entry: keeps the original NavigationLink destination and the
    /// readiness gate, but shows an icon, a one-line description and a clear
    /// "needs setup" state instead of a bare greyed-out row.
    @ViewBuilder
    private func tweak<Destination: View>(_ icon: String, _ color: Color,
                                          _ title: String, _ subtitle: String,
                                          locked: Bool,
                                          @ViewBuilder destination: () -> Destination) -> some View {
        NavigationLink {
            destination()
        } label: {
            TweakRowLabel(icon: icon, color: color, title: title, subtitle: subtitle, locked: locked)
        }
        .disabled(locked)
    }
}

private struct TweakRowLabel: View {
    let icon: String
    let color: Color
    let title: String
    let subtitle: String
    let locked: Bool

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(locked ? Color.gray.opacity(0.45) : color)
                .frame(width: 30, height: 30)
                .overlay(Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white))

            VStack(alignment: .leading, spacing: 2) {
                Text(L(title))
                    .foregroundColor(locked ? .secondary : .primary)
                Text(L(subtitle))
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }

            if locked {
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: "lock.fill")
                    Text(L("Needs setup"))
                }
                .font(.caption2)
                .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}
