//
//  RemoteView.swift
//  lara
//
//  Created by ruter on 17.04.26.
//

import SwiftUI

struct RemoteView: View {
    @ObservedObject var mgr: laramgr
    @AppStorage("statusBarTimeFormat") private var statusBarTimeFormat: String = "HH:mm"
    @State private var statusClockResult = ""
    @State private var running: Bool = false
    @State private var columns: Int = 5
    @AppStorage("rcdockunlimited") private var rcdockunlimited: Bool = false
    @State private var hsRows: Int = 6
    @State private var hsColumns: Int = 4

    @State private var islandGlowColor = Color.purple
    @AppStorage("nativeIslandGlowRadius") private var islandGlowRadius = 18.0
    @AppStorage("nativeIslandGlowOpacity") private var islandGlowOpacity = 0.8

    @AppStorage("nativeIslandGlowKeepVisible") private var islandGlowKeepVisible = true

    @AppStorage("statusTintWiFi") private var statusTintWiFi = "#39D5FF"
    @AppStorage("statusTintCellular") private var statusTintCellular = "#A783FF"
    @AppStorage("statusTintNetwork") private var statusTintNetwork = "#FFB755"
    @AppStorage("statusTintBattery") private var statusTintBattery = "#4BDF88"
    @State private var statusColorsResult = ""

    @AppStorage("animeClockAnimated") private var animeClockAnimated = true
    @AppStorage("animeClockSeconds") private var animeClockSeconds = false
    @AppStorage("animeClockScale") private var animeClockScale = 1.0
    @AppStorage("animeClockTintEnabled") private var animeClockTintEnabled = false
    @AppStorage("animeClockTintHex") private var animeClockTintHex = "#FF9500"
    @AppStorage("animeClockOffset") private var animeClockOffset = 0.0
    @State private var animeClockResult = ""

    @AppStorage("homeSnowDensity") private var homeSnowDensity = 20.0
    @AppStorage("homeSnowSize") private var homeSnowSize = 4.0
    @AppStorage("homeSnowSpeed") private var homeSnowSpeed = 55.0
    @AppStorage("homeSnowFillScreen") private var homeSnowFillScreen = true
    @State private var homeSnowResult = ""

    private var dockMaxColumns: Int { rcdockunlimited ? 50 : 10 }

    var body: some View {
        List {
            homeSnowSection
            Section {
                Toggle("Animated characters", isOn: $animeClockAnimated)
                Toggle("Show seconds", isOn: $animeClockSeconds)
                Text("Size: \(Int((animeClockScale * 100).rounded()))%")
                Slider(value: $animeClockScale, in: 0.6...1.6, step: 0.05)
                Toggle("Tint characters", isOn: $animeClockTintEnabled)
                if animeClockTintEnabled {
                    ColorPicker("Tint color", selection: colorBinding($animeClockTintHex), supportsOpacity: false)
                }
                Text("Vertical offset: \(Int(animeClockOffset)) pt")
                Slider(value: $animeClockOffset, in: -100...140, step: 2)
                Button("Apply Anime Clock") {
                    applyAnimeClock(enabled: true)
                }
                Button("Restore Stock Clock") {
                    applyAnimeClock(enabled: false)
                }
                if !animeClockResult.isEmpty { Text(animeClockResult).font(.footnote).textSelection(.enabled) }
            } header: { Text("Anime Clock") }
              footer: { Text("Animated lock-screen characters with optional seconds and adjustable size, position, and tint. Keeps your date. Apply, then lock the phone. Artwork: tr3tol/FlexClock; original artists retain their rights.") }
              .disabled(!mgr.rcready || running)
            Section {
                Button("Arm Shake Toggle") {
                    run("Shake Toggle") { lara_gravity_toggle(mgr.sbProc) ?? "No result" }
                }
                Button("Restore Icons") {
                    run("Restore Icons") { lara_gravity(mgr.sbProc, false, 1.0, 0.35) ?? "No result" }
                }
            } header: { Text("Gravity") }
              footer: { Text("Arm Shake Toggle to drop and smoothly restore icons with separate shakes. Wait a second between shakes. Restore Icons turns off physics and motion monitoring.") }
              .disabled(!mgr.rcready || running)
            statusBarColorsSection
            Section {
                Toggle("Keep glow visible", isOn: $islandGlowKeepVisible)
                ColorPicker("Glow color", selection: $islandGlowColor, supportsOpacity: false)
                VStack(alignment: .leading) {
                    Text("Radius: \(Int(islandGlowRadius)) pt")
                    Slider(value: $islandGlowRadius, in: 1...40, step: 1)
                }
                VStack(alignment: .leading) {
                    Text("\(islandGlowKeepVisible ? "Minimum intensity" : "Intensity"): \(Int(islandGlowOpacity * 100))%")
                    Slider(value: $islandGlowOpacity, in: 0...1, step: 0.05)
                }
                Button("Apply Glow") { applyIslandGlow(enabled: true) }
                Button("Restore Original Shadow") { applyIslandGlow(enabled: false) }
            } header: {
                Text("Dynamic Island Glow")
            } footer: {
                Text("Choose the glow color, softness, and intensity. Keep glow visible maintains the effect while the Island changes shape. Disable other Island glow effects first.")
            }
            .disabled(!mgr.rcready || running)
            Section {
                TextField("Date format (e.g. HH:mm:ss)", text: $statusBarTimeFormat)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                Button("Use HH:mm:ss") { statusBarTimeFormat = "HH:mm:ss" }
                Button("Apply Time Format") {
                    run("Status Bar Time Format") {
                        let result = lara_status_clock(mgr.sbProc, true, statusBarTimeFormat) ?? "No result"
                        DispatchQueue.main.async { statusClockResult = result }
                        return result
                    }
                }
                Button("Restore Time Format") {
                    run("Restore Status Clock") {
                        let result = lara_status_clock(mgr.sbProc, false, statusBarTimeFormat) ?? "No result"
                        DispatchQueue.main.async { statusClockResult = result }
                        return result
                    }
                }
                if !statusClockResult.isEmpty {
                    Text(statusClockResult).font(.footnote).textSelection(.enabled)
                }
            } header: {
                Text("Status Bar Time Format")
            } footer: {
                Text("Formats with seconds refresh every second in SpringBoard. Restore stops the timer and returns the original format. Reapply after respring. Status bars inside apps may use their own clock.")
            }
            .disabled(!mgr.rcready || running)

            Section {
                Button {
                    run("Hide Icon Labels") {
                        let hidden = hide_icon_labels(mgr.sbProc)
                        return "hide_icon_labels() -> \(hidden)"
                    }
                } label: {
                    Text("Hide Icon Labels")
                }
            } header: {
                Text("SpringBoard")
            }

            Section {
                Stepper(value: $hsColumns, in: 1...10) {
                    HStack {
                        Text("Home screen columns")
                        Spacer()
                        Text("\(hsColumns)")
                            .foregroundColor(.secondary)
                            .monospacedDigit()
                    }
                }
                
                Stepper(value: $hsRows, in: 1...10) {
                    HStack {
                        Text("Home screen rows")
                        Spacer()
                        Text("\(hsRows)")
                            .foregroundColor(.secondary)
                            .monospacedDigit()
                    }
                }

                Button {
                    run("Patch Home Screen Grid \(hsColumns)x\(hsRows)") {
                        return patch_homescreen_grid(mgr.sbProc, Int32(hsColumns), Int32(hsRows))
                            ? "patch_homescreen_grid(\(hsColumns), \(hsRows)) -> ok"
                            : "patch_homescreen_grid(\(hsColumns), \(hsRows)) -> failed"
                    }
                } label: {
                    Text("Apply Home Screen Grid")
                }
            }

            Section {
                Stepper(value: $columns, in: 1...dockMaxColumns) {
                    HStack {
                        Text("Dock columns")
                        Spacer()
                        Text("\(columns)")
                            .foregroundColor(.secondary)
                            .monospacedDigit()
                    }
                }
                .onChange(of: rcdockunlimited) { _ in
                    if !rcdockunlimited, columns > 10 {
                        columns = 10
                    }
                }

                Button {
                    run("Apply Dock Columns=\(columns)") {
                        let result = set_dock_icon_count(mgr.sbProc, Int32(columns))
                        return result == 0
                            ? "set_dock_icon_count(\(columns)) -> ok"
                            : "set_dock_icon_count(\(columns)) -> failed (\(result))"
                    }
                } label: {
                    Text("Apply Dock Columns")
                }
            }

            Section {
                Button {
                    run("Enable Upside Down") {
                        let result = enable_upside_down(mgr.sbProc)
                        return result == 0
                            ? "enable_upside_down() -> ok"
                            : "enable_upside_down() -> failed (\(result))"
                    }
                } label: {
                    Text("Enable Upside Down")
                }
            }


            Section {
                Button {
                    run("Enable Grid App Switcher") {
                        let result = enable_grid_app_switcher(mgr.sbProc)
                        return result == 0
                            ? "enable_grid_app_switcher() -> ok"
                            : "enable_grid_app_switcher() -> failed (\(result))"
                    }
                } label: {
                    Text("Enable Grid App Switcher (Broken animation)")
                }
                
            }

            if #available(iOS 17.4, *) {
                Section {
                    Button {
                        mgr.rcinitDaemon(serviceName: "com.apple.xpc.amsaccountsd", process: "amsaccountsd", migbypass: false) { proc in
                            guard let proc else {
                                mgr.logmsg("rc init failed")
                                return
                            }
                            mgr.logmsg("rc init succeeded!")
                            mgr.eligibilitystate = euenabler_overwrite_eligibility(proc) == 0
                            mgr.logmsg("overwrite_eligibility() returned: \(mgr.eligibilitystate! ? "success" : "failure")")
                            proc.destroy()
                        }
                    } label: {
                        HStack {
                            Text("Overwrite eligibility (one time setup)")
                            if let state = mgr.eligibilitystate {
                                Spacer()
                                if state {
                                    Image(systemName: "checkmark.circle")
                                        .foregroundColor(.green)
                                } else {
                                    Image(systemName: "xmark.circle")
                                        .foregroundColor(.red)
                                }
                            }
                        }
                    }
                    .disabled(mgr.eligibilitystate ?? false)
                    
                    Button {
                        mgr.eu1progress = 0.0
                        mgr.eu2progress = 0.0
                        mgr.eu1running = true
                        mgr.eu2running = true
                        mgr.rcinitDaemon(serviceName: "com.apple.managedappdistributiond.xpc", process: "managedappdistributiond", migbypass: false) { proc in
                            guard let proc else {
                                mgr.logmsg("rc init failed")
                                mgr.eu1running = false
                                return
                            }
                            mgr.logmsg("rc init succeeded!")
                            euenabler_override_country_code(proc) { progress in
                                DispatchQueue.main.async {
                                    self.mgr.eu1progress = progress
                                }
                            }
                            proc.destroy()
                            DispatchQueue.main.async {
                                mgr.eu1running = false
                            }
                        }
                        // fix unable to load app info
                        mgr.rcinitDaemon(serviceName: "com.apple.appstorecomponentsd.xpc", process: "appstorecomponentsd", migbypass: false) { proc in
                            guard let proc else {
                                mgr.logmsg("rc init failed")
                                mgr.eu2running = false
                                return
                            }
                            mgr.logmsg("rc init succeeded!")
                            euenabler_override_country_code(proc) { progress in
                                DispatchQueue.main.async {
                                    self.mgr.eu2progress = progress
                                }
                            }
                            proc.destroy()
                            DispatchQueue.main.async {
                                mgr.eu2running = false
                            }
                        }
                    } label: {
                        HStack {
                            if mgr.eu1running || mgr.eu2running {
                                ProgressView(value: (mgr.eu1progress + mgr.eu2progress)/2)
                                    .progressViewStyle(.circular)
                                    .frame(width: 18, height: 18)
                                Text("Running...")
                                Spacer()
                                Text("\(Int((mgr.eu1progress + mgr.eu2progress)/2 * 100))%")
                            } else {
                                Text("Enable Spoof EU Region")
                                Spacer()
                                if mgr.eu1progress + mgr.eu2progress == 2 {
                                    Image(systemName: "checkmark.circle")
                                        .foregroundColor(.green)
                                } else if mgr.dsattempted && mgr.dsfailed {
                                    Image(systemName: "xmark.circle")
                                        .foregroundColor(.red)
                                }
                            }
                        }
                    }
                    .disabled(mgr.eu1running || mgr.eu2running || mgr.eu1progress+mgr.eu2progress == 2)
                } footer: {
                    Text("Enables installing of EU/Japan Marketplace apps.")
                }
                .disabled(isdebugged() || mgr.rcrunning || !mgr.rcready)
            }
            
            Section {
                Button {
                    if mgr.ytProc == nil {
                        mgr.ytProc = RemoteCall(process: "youtube", useMigFilterBypass: false)
                    }
                    if let yt = mgr.ytProc {
                        youtube_tweak(yt)
                    } else {
                        mgr.logmsg("(rc) youtube remote call failed")
                    }
                } label: {
                    Text("Generic Youtube Tweaks")
                }
                .disabled(!mgr.rcready)
            }
            
            Section {
                Button {
                    _ = mgr.rccall(name: "exit", args: [0], timeout: 100)
                } label: {
                    Text("Respring")
                }
                .disabled(!mgr.rcready)
            } header: {
                Text("Tools")
            }
            
        }
        .navigationTitle(Text("Tweaks"))

    }

    private var homeSnowSection: some View {
        Section {
            Toggle("Fill whole screen", isOn: $homeSnowFillScreen)
            Text("Density: \(Int(homeSnowDensity))")
            Slider(value: $homeSnowDensity, in: 8...40, step: 1)
            Text("Flake size: \(Int(homeSnowSize)) pt")
            Slider(value: $homeSnowSize, in: 2...8, step: 1)
            Text("Fall speed: \(Int(homeSnowSpeed))")
            Slider(value: $homeSnowSpeed, in: 25...120, step: 5)
            Button("Apply Snow") { applyHomeSnow(enabled: true) }
            Button("Remove Snow") { applyHomeSnow(enabled: false) }
            if !homeSnowResult.isEmpty { Text(homeSnowResult).font(.footnote) }
        } header: { Text("Home Screen Snow") }
          footer: { Text("Fill whole screen spawns flakes throughout the screen; turn it off for snowfall from the top. Snow does not block touches. Apply, then return Home. Particle density is limited automatically. Remove Snow stops the effect; reapply after a respring.") }
          .disabled(!mgr.rcready || running)
    }

    private func applyHomeSnow(enabled: Bool) {
        run(enabled ? "Home Screen Snow" : "Remove Snow") {
            lara_home_snow(mgr.sbProc, enabled, homeSnowDensity, homeSnowSize, homeSnowSpeed, homeSnowFillScreen) ?? "Snow failed: no result."
        } onComplete: { result in
            homeSnowResult = isRemoteCallFailure(result) ? "Could not update the snow." : enabled ? "Snow applied. Return Home." : "Snow removed."
        }
    }

    private func applyAnimeClock(enabled: Bool) {
        let height = 92.0 * animeClockScale
        let tint: String? = animeClockTintEnabled ? animeClockTintHex : nil
        run(enabled ? "Anime Clock" : "Restore Clock") {
            lara_flexclock(mgr.sbProc, enabled, animeClockAnimated, height, animeClockOffset, tint, animeClockSeconds) ?? "Anime Clock: failed to apply."
        } onComplete: { result in
            animeClockResult = isRemoteCallFailure(result) ? "Could not update the clock." : enabled ? "Clock applied." : "Stock clock restored."
        }
    }

    private var statusBarColorsSection: some View {
        Section {
            ColorPicker("Wi-Fi", selection: colorBinding($statusTintWiFi), supportsOpacity: false)
            ColorPicker("Cellular signal", selection: colorBinding($statusTintCellular), supportsOpacity: false)
            ColorPicker("5G / LTE", selection: colorBinding($statusTintNetwork), supportsOpacity: false)
            ColorPicker("Battery", selection: colorBinding($statusTintBattery), supportsOpacity: false)
            Button("Apply Status Bar Colors") { applyStatusBarColors(enabled: true) }
            Button("Restore Status Bar Colors") { applyStatusBarColors(enabled: false) }
            if !statusColorsResult.isEmpty {
                Text(statusColorsResult).font(.footnote).textSelection(.enabled)
            }
        } header: {
            Text("Status Bar Colors")
        } footer: {
            Text("Colors apply to the SpringBoard status bar on the Home Screen. Battery percentage keeps its system appearance. Restore removes the custom colors.")
        }
        .disabled(!mgr.rcready || running)
    }

    private func colorBinding(_ hex: Binding<String>) -> Binding<Color> {
        Binding {
            let value = UInt32(hex.wrappedValue.dropFirst(), radix: 16) ?? 0xFFFFFF
            return Color(red: Double((value >> 16) & 255) / 255,
                         green: Double((value >> 8) & 255) / 255,
                         blue: Double(value & 255) / 255)
        } set: { color in
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            guard UIColor(color).getRed(&r, green: &g, blue: &b, alpha: &a) else { return }
            let components = [r, g, b].map { Int((min(1, max(0, $0)) * 255).rounded()) }
            hex.wrappedValue = String(format: "#%02X%02X%02X", components[0], components[1], components[2])
        }
    }

    private func applyStatusBarColors(enabled: Bool) {
        let palette = ["wifi": statusTintWiFi, "cellular": statusTintCellular,
                       "network": statusTintNetwork, "battery": statusTintBattery]
        guard let data = try? JSONSerialization.data(withJSONObject: palette),
              let json = String(data: data, encoding: .utf8) else { return }
        run(enabled ? "Status Bar Colors" : "Restore Status Bar Colors") {
            status_bar_apply_colors(mgr.sbProc, enabled, json) ?? "Status bar: failed to apply."
        } onComplete: { result in
            statusColorsResult = isRemoteCallFailure(result) ? "Could not update the colors." : enabled ? "Colors applied to SpringBoard." : "System colors restored."
        }
    }

    private func applyIslandGlow(enabled: Bool) {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        guard UIColor(islandGlowColor).getRed(&red, green: &green, blue: &blue, alpha: &alpha) else { return }
        let r = Double(red), g = Double(green), b = Double(blue)
        let radius = islandGlowRadius, opacity = islandGlowOpacity, keepVisible = islandGlowKeepVisible
        run(enabled ? "Dynamic Island Glow" : "Restore Island Shadow") {
            dynamic_island_apply_native(mgr.sbProc, enabled, r, g, b, radius, opacity, keepVisible) ?? "Island Glow: failed to apply."
        }
    }

    private func run(_ name: String, _ work: @escaping () -> String, onComplete: ((String) -> Void)? = nil) {
        guard mgr.rcready, !running else { return }
        running = true
        mgr.logmsg("(rc) \(name)...")

        DispatchQueue.global(qos: .userInitiated).async {
            let result = work()
            DispatchQueue.main.async {
                self.mgr.logmsg("(rc) \(result)")
                onComplete?(result)
                if self.isRemoteCallFailure(result) {
                    Alertinator.shared.alert(title: LF("%@ Failed", name), body: result)
                }
                self.running = false
            }
        }
    }

    private func isRemoteCallFailure(_ result: String) -> Bool {
        let first = result.components(separatedBy: .newlines).first?.lowercased() ?? ""
        return first.contains("failed") || first.contains("could not") ||
            first.contains("unavailable") || first.contains("invalid") ||
            first.contains("not ready") || first.contains("not initialized") ||
            first.hasPrefix("anime clock:") || first.hasPrefix("status bar:") ||
            first.hasPrefix("status live:") || first.contains("-> -1")
    }
}
