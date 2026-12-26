# Deskflow Edges for Apple Silicon

[中文安装](#在-mac-上安装) · [English setup](#install-on-a-mac) · [0.4.0 source](https://github.com/Albert7519/deskflow-display-edges/tree/edges-0.4.0) · [Formula](Formula/deskflow-edges.rb)

在 Mac 上拖动屏幕，让鼠标从两块屏幕贴合的边缘穿过去。例如把 Windows 放在外接显示器右侧、Mac 内屏上方，就可以从外屏向右进入 Windows，再向下回到 Mac 内屏。

这是一款基于 Deskflow 1.27.0 的独立源码预览版。**只在提供键盘和鼠标的 Apple Silicon Mac 上运行下面的命令。** Windows 继续用原版 Deskflow 客户端。

## 在 Mac 上安装

### 1. 检查环境

打开「终端」，逐行执行。

```sh
uname -m
xcode-select -p
brew --version
```

第一行应显示 `arm64`。Intel Mac 不在本版支持范围内。如果 Apple Silicon Mac 显示 `x86_64`，请使用原生终端。第二行应显示开发工具目录。缺少开发工具时，可在这台待安装的 Mac 上运行 `xcode-select --install` 并完成系统提示。找不到 `brew` 时，按 [Homebrew 官网](https://brew.sh/)的说明安装并完成终端环境设置，然后重新检查。

### 2. 安装并检查

先阅读上面的配方。它来自独立维护的第三方仓库。Homebrew 提示信任时，请核对来源和配方名称。

```sh
brew install --formula albert7519/edges/deskflow-edges
brew test albert7519/edges/deskflow-edges
```

第一条命令会获取源码及依赖，校验 0.4.0 源码 ZIP，并在本机编译。首次安装需要耐心等待。项目编译限制为一次一个任务。第二条命令检查启动脚本、应用版本、本地签名和核心程序。出现错误时先停在这一步。

### 3. 启动 Mac 服务端

如果同一台 Mac 已运行其他 Deskflow 服务端，请等到可以中断共享时再切换，避免两个服务端同时运行。安装过程不会替换「应用程序」中的旧版。以后也用这条命令启动。

```sh
deskflow-edges
```

若系统提示辅助功能权限，确认信任这次构建后，在「系统设置 → 隐私与安全性 → 辅助功能」中核对本次构建的 Deskflow Edges。应用采用本地临时签名，升级后可能需要重新授权。可用下面的命令在访达中定位 Homebrew 管理的应用。

```sh
open -R "$(brew --prefix deskflow-edges)/libexec/Deskflow Edges.app"
```

### 4. 连接 Windows 并调整布局

1. 确认两台电脑可以通过局域网互相访问。Windows 上打开[原版 Deskflow](https://github.com/deskflow/deskflow/releases)，选择客户端，记下软件显示的计算机名称。已装客户端可以继续用。
2. 在 Mac 上选择服务端，在服务器配置网格中添加 Windows，名称与上一步完全一致。启动共享，记下 Mac 的局域网地址。
3. 在 Windows 客户端的服务器地址栏输入该 Mac 地址并连接。保持 TLS 开启。两边分别将弹窗指纹与对方的本地指纹核对，一致后才接受。
4. 在 Mac 上点「调整布局…」，把 Windows 方块拖到相邻位置。蓝线表示可双向穿越的边。仅角点相碰无法通行。白色角点用于缩放远端映射，双箭头用于调整分界。
5. 点「完成」。移动 Mac 本地屏幕后，需要在 15 秒内确认。保存改动会短暂重启服务端。让鼠标沿蓝线位置来回穿越验证。

每台远端电脑显示为一个完整桌面。Mac 的本地显示器须处于扩展模式且彼此连通。若当前屏幕或客户端与保存的布局不匹配，应用会暂时回到「标准网格」。[布局指南](https://github.com/Albert7519/deskflow-display-edges/blob/edges-0.4.0/docs/DisplayEdges.md)

### 常见问题

- **找不到配方**　核对命令拼写，确认能打开[配方仓库](https://github.com/Albert7519/homebrew-edges)，再运行 `brew tap albert7519/edges` 并重试安装。
- **校验值或签名不匹配**　停止安装或启动，保留错误信息。[反馈问题](https://github.com/Albert7519/deskflow-display-edges/issues)时请去掉地址、指纹、配置和个人路径。
- **找不到应用**　从终端运行 `deskflow-edges`。核心程序显示上游版本 1.27.0，应用预览版本是 0.4.0。

### 后续更新与卸载

有新版本时，先在合适的时间停止共享，然后运行更新命令。升级会按新配方重新编译。

```sh
brew update
brew upgrade albert7519/edges/deskflow-edges
```

仅当决定移除此版本时，退出该应用后运行下面的命令。卸载保留用户配置。如需移除 tap，先确认没有在使用它的其他配方。

```sh
brew uninstall albert7519/edges/deskflow-edges
brew untap albert7519/edges
```

## Install on a Mac

This independent 0.4.0 preview builds the Mac server from source. Use a native Apple Silicon terminal, Xcode Command Line Tools and [Homebrew](https://brew.sh/). Review the [third-party formula](Formula/deskflow-edges.rb) before trusting it. Homebrew fetches dependencies and verifies the source archive. The project builds one job at a time.

```sh
brew install --formula albert7519/edges/deskflow-edges
brew test albert7519/edges/deskflow-edges
```

When ready to switch servers, quit the other Deskflow server on this Mac. Run `deskflow-edges` to launch the Homebrew copy. It lives under the formula's `libexec` directory. Grant Accessibility only to a build you trust. This is a local ad-hoc signature. An upgrade may require another approval.

On Windows, use the [regular Deskflow client](https://github.com/deskflow/deskflow/releases). Add its exact computer name to the Mac server grid. Connect to the Mac's LAN address. Keep TLS enabled and compare both fingerprints. Open **Arrange…**, drag screens together and test both directions across the blue segments. **Done** restarts sharing when routes change. Confirm changes to Mac display positions within 15 seconds.

Each remote gets one desktop rectangle. Local displays must stay connected in extended mode. [Setup and limitations](https://github.com/Albert7519/deskflow-display-edges/blob/edges-0.4.0/docs/DisplayEdges.md) · [Report an issue](https://github.com/Albert7519/deskflow-display-edges/issues)

## License

This tap uses [GPL-2.0-only](LICENSE). The application is based on [Deskflow](https://github.com/deskflow/deskflow). See its [license](https://github.com/Albert7519/deskflow-display-edges/blob/edges-0.4.0/LICENSE), [OpenSSL exception](https://github.com/Albert7519/deskflow-display-edges/blob/edges-0.4.0/LICENSES/LicenseRef-OpenSSL-Exception.txt) and file-specific notices.
