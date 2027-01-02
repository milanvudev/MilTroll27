import SwiftUI
import UIKit
import Darwin

@main
struct MilTrollProbeApp: App {
    var body: some Scene {
        WindowGroup {
            ProbeView()
        }
    }
}

struct ProbeView: View {
    @State private var report = DeviceProbe.makeReport()

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("MilTroll27")
                            .font(.largeTitle.bold())
                        Text("Device Probe")
                            .font(.title3)
                            .foregroundColor(.secondary)
                    }

                    Text("Công cụ chỉ đọc để ghi nhận thông tin thiết bị và phiên bản hệ điều hành. Không cài đặt thành phần hệ thống, không yêu cầu quyền root và không thay đổi cấu hình thiết bị.")
                        .font(.body)

                    Text(report)
                        .font(.system(.footnote, design: .monospaced))
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(Color(UIColor.secondarySystemBackground))
                        .cornerRadius(12)

                    Button {
                        report = DeviceProbe.makeReport()
                    } label: {
                        Label("Làm mới báo cáo", systemImage: "arrow.clockwise")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)

                    if #available(iOS 16.0, *) {
                        ShareLink(item: report) {
                            Label("Chia sẻ báo cáo", systemImage: "square.and.arrow.up")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                    }

                    Text("Báo cáo không thu thập serial number, UDID, Apple ID hoặc tên thiết bị cá nhân.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

enum DeviceProbe {
    static func sysctlString(_ key: String) -> String {
        var size = 0
        let queryStatus = key.withCString {
            sysctlbyname($0, nil, &size, nil, 0)
        }

        guard queryStatus == 0, size > 0 else {
            return "Unavailable"
        }

        var buffer = [CChar](repeating: 0, count: size)
        let readStatus = key.withCString { keyPointer in
            buffer.withUnsafeMutableBufferPointer { storage in
                sysctlbyname(keyPointer, storage.baseAddress, &size, nil, 0)
            }
        }

        guard readStatus == 0 else {
            return "Unavailable"
        }
        return String(cString: buffer)
    }

    static func makeReport() -> String {
        let info = Bundle.main.infoDictionary ?? [:]
        let appVersion = info["CFBundleShortVersionString"] as? String ?? "1.0"
        let buildVersion = info["CFBundleVersion"] as? String ?? "1"
        let timestamp = ISO8601DateFormatter().string(from: Date())

        return """
        MILTROLL27 DEVICE PROBE
        Generated: \(timestamp)

        Device family: \(UIDevice.current.model)
        ProductType (hw.machine): \(sysctlString("hw.machine"))
        Hardware model (hw.model): \(sysctlString("hw.model"))

        iOS version: \(UIDevice.current.systemVersion)
        OS build (kern.osversion): \(sysctlString("kern.osversion"))

        App bundle ID: \(Bundle.main.bundleIdentifier ?? "Unavailable")
        App version: \(appVersion) (\(buildVersion))
        Build architecture: arm64

        Collection mode: read-only
        Serial / UDID collection: disabled
        Privileged entitlements: none
        """
    }
}
