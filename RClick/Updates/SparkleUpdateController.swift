import Combine
import Foundation
import OSLog
import Sparkle

/// GitHub 渠道的更新入口。持有未启动的 Sparkle 标准控制器，进度、错误和安装界面由 Sparkle 提供。
@MainActor
final class UpdateController: ObservableObject {
    var actionTitle: String {
        String(localized: "Check for Updates")
    }

    let manualDownloadURL = URL(string: "https://github.com/wflixu/RClick/releases")

    @Published private(set) var canCheckForUpdates = false

    private let updaterController: SPUStandardUpdaterController
    private var didStart = false

    @AppLog(category: "UpdateController")
    private var logger

    init() {
        updaterController = SPUStandardUpdaterController(
            startingUpdater: false,
            updaterDelegate: nil,
            userDriverDelegate: nil
        )
        updaterController.updater.publisher(for: \.canCheckForUpdates)
            .receive(on: DispatchQueue.main)
            .assign(to: &$canCheckForUpdates)
    }

    /// 幂等。初始化失败时保留错误日志，不把失败记成已经启动。
    func start() {
        guard !didStart else { return }
        do {
            try updaterController.updater.start()
            didStart = true
        } catch {
            logger.error("Sparkle updater failed to start: \(error.localizedDescription, privacy: .public)")
        }
    }

    func checkForUpdates() {
        updaterController.checkForUpdates(nil)
    }
}
