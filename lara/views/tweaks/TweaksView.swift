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
                Section(header: HeaderLabel(text: "Larp", icon: "sparkles")) {
                    NavigationLink("Effects & Customization", destination: RemoteView(mgr: mgr))
                        .disabled(!mgr.rcready)
                    NavigationLink("Icon Shapes", destination: IconShapesView(mgr: mgr))
                        .disabled(!mgr.rcready)
                    NavigationLink("iPad Dock", destination: FloatingDockView(mgr: mgr))
                        .disabled(!mgr.rcready)
                    NavigationLink("Drag Coefficient", destination: DragCoefficientView(mgr: mgr))
                        .disabled(!mgr.rcready)
                }
                Section(header: HeaderLabel(text: "SpringBoard", icon: "house")) {
                    NavigationLink("Liquid Glass", destination: LiquidGlassView())
                        .disabled(!mgr.vfsready)

                }
                
                Section(header: HeaderLabel(text: "Lock Screen", icon: "lock")) {
                    NavigationLink("Passcode Theme", destination: PasscodeView(mgr: mgr))
                        .disabled(!mgr.sbxready)
                }
                
                Section(header: HeaderLabel(text: "Apps", icon: "app")) {
                    NavigationLink("Card Overwrite", destination: CardView())
                        .disabled(!mgr.vfsready)
                    NavigationLink("App Decrypt", destination: DecryptView())
                        .disabled(!mgr.sbxready)
                    NavigationLink("3 App Bypass", destination: AppsView())
                        .disabled(!mgr.sbxready)
                    NavigationLink("Unblacklist", destination: WhitelistView())
                        .disabled(!mgr.sbxready)
                    NavigationLink("JIT Enabler", destination: JitView())
                        .disabled(!mgr.sbxready)
                    NavigationLink("Camera Tweaks", destination: CameraTweaksView(mgr: mgr))
                        .disabled(!mgr.sbxready && !mgr.vfsready)
                }
                
                Section(header: HeaderLabel(text: "User Interface", icon: "eye")) {
                    NavigationLink("Animation Tweaks", destination: AnimationTweaksView(mgr: mgr))
                        .disabled(!mgr.sbxready && !mgr.vfsready)
                    NavigationLink("dirtyZero", destination: dirtyZeroView())
                        .disabled(!mgr.vfsready)
                    NavigationLink("Show Hidden Icons", destination: ShowHiddenIconsView(mgr: mgr))
                        .disabled(!mgr.sbxready && !mgr.vfsready)
                    NavigationLink("MobileGestalt", destination: GestaltView(mgr: mgr))
                        .disabled(!mgr.sbxready)
                    NavigationLink("Font Overwrite", destination: FontPicker(mgr: mgr))
                        .disabled(!mgr.vfsready)
                    NavigationLink("SystemColor Patcher", destination: SystemColor(mgr: mgr))
                        .disabled(!mgr.sbxready || !mgr.vfsready)
                }
                
                Section(header: HeaderLabel(text: "System", icon: "gear")) {
                    NavigationLink("System Tweaks", destination: SystemTweaksView(mgr: mgr))
                        .disabled(!mgr.sbxready && !mgr.vfsready)
                    NavigationLink("Flag Flipper", destination: FeatureFlagsView(mgr: mgr))
                        .disabled(!mgr.sbxready && !mgr.vfsready)
                    NavigationLink("VarClean", destination: VarCleanView())
                        .disabled(!mgr.sbxready)
                    NavigationLink("Custom Overwrite", destination: CustomView(mgr: mgr))
                        .disabled(!mgr.vfsready)
                    NavigationLink("OTA Updates", destination: OTAView(mgr: mgr))
                    NavigationLink("Screen Time", destination: ScreenTimeView(mgr: mgr))
                }

                Section(header: HeaderLabel(text: "Lara", icon: "puzzlepiece.extension")) {
                    NavigationLink("Tweak Loader", destination: LaraLoaderScreen())
                }
                
                Section(header: HeaderLabel(text: "Cyanide Ports", icon: "shippingbox")) {
                    NavigationLink("Home / SpringBoard / Lock Screen", destination: CyanideHomeTweaksView(mgr: mgr))
                        .disabled(!mgr.dsready)
                    NavigationLink("Status / Theming / System", destination: CyanideStatusHubView(mgr: mgr))
                        .disabled(!mgr.dsready)
                    NavigationLink("Tools & JS Tweaks", destination: CyanideToolsView())
                        .disabled(!mgr.dsready)
                }

                NavigationLink("Extra Tools", destination: ToolsView())
            }
            .disabled(!mgr.dsready)
            .navigationTitle("Tweaks")

        }
    }
}
