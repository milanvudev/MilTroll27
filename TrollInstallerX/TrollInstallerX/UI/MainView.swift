import SwiftUI
import UIKit

struct MainView: View {
    @State private var isShowingSettings = false
    @State private var isShowingCredits = false
    @State private var isShowingMDCAlert = false
    @State private var isShowingOTAAlert = false
    @State private var isShowingHelperAlert = false
    @State private var isInstalling = false
    @State private var installationFinished = false

    @ObservedObject var helperView = HelperAlert.shared

    let device = Device()

    private let milTrollGradient = LinearGradient(
        colors: [
            Color(red: 0.16, green: 0.08, blue: 0.38),
            Color(red: 0.35, green: 0.16, blue: 0.65),
            Color(red: 0.10, green: 0.22, blue: 0.55)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.05, green: 0.04, blue: 0.12),
                        Color(red: 0.12, green: 0.06, blue: 0.28),
                        Color(red: 0.04, green: 0.10, blue: 0.24)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    Spacer(minLength: 16)

                    // Header
                    VStack(spacing: 8) {
                        Image("Icon")
                            .resizable()
                            .scaledToFit()
                            .frame(
                                width: min(geometry.size.width / 4, 110),
                                height: min(geometry.size.width / 4, 110)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 26, style: .continuous)
                                    .stroke(milTrollGradient, lineWidth: 2)
                            )
                            .shadow(color: Color(red: 0.45, green: 0.20, blue: 0.90).opacity(0.45), radius: 18)

                        Text("MilTroll")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.35), radius: 6)

                        Text("CoreTrust Installer")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundColor(Color(red: 0.75, green: 0.65, blue: 1.0))

                        Text("By MilanVu")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.70))

                        Text("iOS 27")
                            .font(.system(size: 12, weight: .regular, design: .rounded))
                            .foregroundColor(.white.opacity(0.55))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.bottom, 22)

                    // Menu: Settings + Credits
                    if !isInstalling {
                        MenuView(
                            isShowingSettings: $isShowingSettings,
                            isShowingCredits: $isShowingCredits,
                            isShowingMDCAlert: $isShowingMDCAlert,
                            isShowingOTAAlert: $isShowingOTAAlert,
                            device: device
                        )
                        .frame(maxWidth: geometry.size.width / 1.2)
                        .fixedSize(horizontal: false, vertical: true)
                        .transition(.scale)
                        .padding(.bottom, 22)
                        .shadow(color: .black.opacity(0.25), radius: 12)
                        .disabled(!device.isSupported)
                    }

                    // Khu vực dưới: KHÔNG dùng ZStack chồng 2 nút
                    if isInstalling {
                        LogView(installationFinished: $installationFinished)
                            .padding()
                            .frame(
                                maxWidth: geometry.size.width / 1.2,
                                maxHeight: geometry.size.height / 1.75
                            )
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .foregroundColor(.white.opacity(0.10))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                                            .stroke(Color.white.opacity(0.14), lineWidth: 1)
                                    )
                                    .shadow(color: .black.opacity(0.30), radius: 14)
                            )
                    } else {
                        VStack(spacing: 14) {
                            // Nút phụ: Refresh App Registrations
                            Button(action: {
                                UIImpactFeedbackGenerator().impactOccurred()
                                DispatchQueue.global().async {
                                    refreshAppRegistrationsCoreTrust()
                                }
                            }) {
                                Text("Refresh App Registrations")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundColor(.white)
                                    .padding()
                                    .frame(maxWidth: .infinity)
                                    .frame(minHeight: 50)
                                    .background(
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .foregroundColor(.white.opacity(0.10))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                    .stroke(Color.white.opacity(0.14), lineWidth: 1)
                                            )
                                            .shadow(color: .black.opacity(0.25), radius: 10)
                                    )
                            }
                            .disabled(!device.supportsCoreTrustInstall)

                            // Nút chính: Install TrollStore
                            Button(action: {
                                if !isShowingCredits &&
                                   !isShowingSettings &&
                                   !isShowingMDCAlert &&
                                   !isShowingOTAAlert {
                                    UIImpactFeedbackGenerator().impactOccurred()
                                    withAnimation {
                                        isInstalling.toggle()
                                    }
                                }
                            }) {
                                Text(device.isSupported ? "Install TrollStore" : "Unsupported")
                                    .font(.system(size: 20, weight: .bold, design: .rounded))
                                    .foregroundColor(device.isSupported ? .white : .secondary)
                                    .padding()
                                    .frame(maxWidth: .infinity)
                                    .frame(minHeight: 62)
                                    .background(
                                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                                            .fill(device.isSupported ? milTrollGradient : LinearGradient(colors: [.white.opacity(0.12)], startPoint: .top, endPoint: .bottom))
                                            .shadow(color: device.isSupported ? Color(red: 0.45, green: 0.20, blue: 0.90).opacity(0.45) : .clear, radius: 16)
                                    )
                            }
                            .disabled(!device.isSupported)
                        }
                        .frame(maxWidth: geometry.size.width / 1.2)
                    }

                    Spacer(minLength: 16)
                }
                .padding(.horizontal)

                if isShowingHelperAlert {
                    PopupView(isShowingAlert: $isShowingHelperAlert, shouldAllowDismiss: false) {
                        PersistenceHelperView(
                            isShowingHelperAlert: $isShowingHelperAlert,
                            allowNoPersistenceHelper: device.supportsDirectInstall
                        )
                    }
                }
            }
        }
        .sheet(isPresented: $isShowingSettings) {
            SettingsView(device: device)
        }
        .sheet(isPresented: $isShowingCredits) {
            CreditsView()
        }
        .alert(isPresented: $isShowingMDCAlert) {
            Alert(
                title: Text("MDC Unsupported"),
                message: Text("MacDirtyCow is not supported on this iOS version."),
                dismissButton: .default(Text("OK"))
            )
        }
        .alert(isPresented: $isShowingOTAAlert) {
            Alert(
                title: Text("OTA Unsupported"),
                message: Text("OTA installation method is not supported on this iOS version."),
                dismissButton: .default(Text("OK"))
            )
        }
        .onChange(of: helperView.showAlert) { new in
            if new {
                withAnimation {
                    isShowingHelperAlert = true
                }
            }
        }
        .onChange(of: isShowingHelperAlert) { new in
            if !new {
                helperView.showAlert = false
            }
        }
        .onChange(of: isInstalling) { _ in
            Task.detached {
                var success = false
                if device.isSupported {
                    if device.supportsCoreTrustInstall {
                        success = await doCoreTrustInstall(device)
                    } else if device.supportsDirectInstall {
                        success = await doDirectInstall(device)
                    } else {
                        success = await doIndirectInstall(device)
                    }
                }
                await MainActor.run {
                    installationFinished = true
                    UINotificationFeedbackGenerator().notificationOccurred(success ? .success : .error)
                }
            }
        }
        .onAppear {
            Task.detached {
                await getUpdatedTrollStore()
            }
        }
    }
}
