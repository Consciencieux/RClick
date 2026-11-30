# 应用更新与主实例交接

GitHub 版由 Sparkle 2.10.1 检查、下载、验证、安装和重启。关于页只提供检查入口、项目链接和手工下载。App Store 版不链接 Sparkle，更新按钮打开 RClick 的商店页面 `id6496849273`。

固定 feed 是 `https://github.com/wflixu/RClick/releases/latest/download/appcast.xml`。每个正式版本上传 `RClick-v<版本>.app.zip`、对应的 `.sha256`、DMG 和签名的 `appcast.xml`。首个 Sparkle 版本仍使用原来的 ZIP 名称，已安装的用户可以手工安装它；之后的 GitHub 更新由 Sparkle 完成。

## 渠道

| 渠道 | Scheme | 更新行为 |
|---|---|---|
| GitHub | `RClick` | 持有 `SPUStandardUpdaterController`，使用 Sparkle 标准界面 |
| App Store | `RClickAppStore` | 打开 `macappstore://apps.apple.com/app/id6496849273`，失败时打开产品网页 |

商店产物不包含 Sparkle framework、XPC、Autoupdate 或 Updater.app，主程序也不链接 Sparkle。

## 主实例

Finder 文件操作只由一个已经就绪的主实例执行。

1. 主实例在 App Group 的 `main-instance.lock` 上取得 `flock` 之后，才初始化数据库、注册消息处理器和启动 Sparkle。
2. 选优顺序是版本、启动时间、PID。当前进程的这三项在启动时固定。自己落败就退出，即使已经拿到锁，也不等待对方。
3. 拿到锁之后，如果还有没有锁的旧副本在运行，就显示它的路径并等待它真正退出。不会在超时后接管。
4. 锁保持到进程结束。退出时不解锁、不删除锁文件。
5. 主应用消息带 `instanceID`。Finder 扩展记录每次点击发送时的目标实例和 `requestID`，两者都匹配的 ack 才结束等待。实例交接后，原宿主仍可以确认自己收到的点击。退出和配置消息按最新宿主记录判断。
6. 扩展优先拉起最近一次记录的宿主。记录失效时，才从当前 appex 上溯到 bundle ID 为 `cn.wflixu.RClick` 的宿主。

## 发布

签名顺序是 Installer.xpc、Downloader.xpc、Autoupdate、Updater.app、Sparkle.framework、FinderSyncExt.appex、RClick.app。Downloader 保留自己的 entitlements。签名不用 `--deep`。

公证并 staple 主程序和 DMG 之后，才从最终主程序制作 ZIP。随后用同一次构建解析到的 Sparkle 2.10.1 `generate_appcast` 签名 feed。生成之后不再改包。

正式发布前要确认所选构建号大于当前稳定版。验收通过后执行：

```bash
gh release edit "$TAG" --repo wflixu/RClick --prerelease=false --latest
```

失败时保留 tag 和草稿，同一 tag 可以重试未公开的草稿。已公开的 Release 需要用新 tag 发布替代构建。发布前在 `RClick/Info.plist` 配置正式公钥，并在 GitHub Actions 配置对应的 `SPARKLE_PRIVATE_KEY`。

## 验证

- `xcodebuild build -scheme RClick` 与 `xcodebuild build -scheme RClickAppStore`
- `xcodebuild test -scheme RClick`
- `scripts/check-localization.py`
- 身份记录、消息路由和实例选优由 `HostIdentityTests`、`HostMessageRoutingTests`、`SingleInstanceGuardTests` 覆盖
