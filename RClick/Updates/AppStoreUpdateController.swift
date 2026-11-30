import AppKit
import Combine

/// App Store 渠道的更新入口。不链接 Sparkle，检查动作打开 RClick 的商店页面。
@MainActor
final class UpdateController: ObservableObject {
    var actionTitle: String {
        String(localized: "Open App Store")
    }

    @Published private(set) var canCheckForUpdates = true

    private let storeURL = URL(string: "macappstore://apps.apple.com/app/id6496849273")!
    private let webURL = URL(string: "https://apps.apple.com/us/app/rclick/id6496849273?mt=12")!

    init() {}

    func start() {}

    func checkForUpdates() {
        if !NSWorkspace.shared.open(storeURL) {
            NSWorkspace.shared.open(webURL)
        }
    }
}
