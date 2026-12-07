<div align="center">
  <img src="docs/images/yundesk-logo.png" width="128" height="128" alt="YunDesk Logo" />
  <h1>YunDesk</h1>
  <p><strong>轻量、极速、支持完全独立自建的跨平台远程桌面</strong></p>
  <p>基于开源神作 <a href="https://github.com/kunkundi/crossdesk">CrossDesk</a>（GPL-3.0）二次开发与体验增强</p>

  <p>
    <img src="https://img.shields.io/badge/platform-macOS%20%7C%20Windows%20%7C%20Android%20%7C%20iOS-2563EB?style=flat-square" alt="Platforms" />
    <img src="https://img.shields.io/badge/license-GPL--3.0--only-10B981?style=flat-square" alt="License: GPL-3.0-only" />
    <img src="https://img.shields.io/badge/upstream-kunkundi%2Fcrossdesk-F59E0B?style=flat-square" alt="Upstream: CrossDesk" />
  </p>
</div>

---

## 🙏 致敬与特别鸣谢（原项目 CrossDesk）

> **本项目（YunDesk）完全基于开源项目 [kunkundi/crossdesk](https://github.com/kunkundi/crossdesk)（作者：DI JUNKUN / `@kunkundi`）进行二次开发与定制。**

在这里必须**狠狠夸赞并由衷致敬原项目作者 [@kunkundi](https://github.com/kunkundi)**！

- **超硬核的底层自研实力**：CrossDesk 底层自研的 `MiniRTC` 传输引擎在画质、延迟、硬件编解码（macOS VideoToolbox / ScreenCaptureKit、Windows WGC / DXGI、Android MediaCodec）和跨平台一致性上做得极其扎实，几乎达到了商业远程桌面软件的水准。
- **优雅的跨端工程架构**：用一套清晰克制的 C++ / Slint / 原生移动端子工程同时覆盖 macOS、Windows、Linux、Android、iOS、Web 与 CLI，代码结构非常干净，二次开发体验极好。
- **无私的开源精神**：作者将如此高质量的跨平台远程桌面完整开源在 GitHub 上，让个人开发者和团队都能拥有真正可控、低延迟、可私有化部署的远控方案。

👉 **如果你喜欢 YunDesk，请务必先去给原项目点一个大大的 Star ⭐⭐⭐：**
**[https://github.com/kunkundi/crossdesk](https://github.com/kunkundi/crossdesk)**

---

## ✨ 相比原版的主要体验增强（YunDesk 定制）

在完整继承 CrossDesk 强大内核的基础上，YunDesk 围绕「多屏办公 + 移动端高效操控 + 个人自建」做了以下深度定制（修改时间：2026-12）：

- **🖥️ 同窗左右 50% / 50% 并排双屏**：无需弹出额外窗口，在同一个远控窗口内直接左右并排同时查看并操作两块远程屏幕，右侧屏幕支持直接鼠标交互，并做了先缩放再处理的性能优化，大幅降低 CPU 与内存占用。
- **🎙️ macOS 零点击语音输入与听写桥接**：Mac 控制端在远程画面按 `Option` 即可自动唤起原生输入桥接，点击工具栏 ⌨️ 图标可直接触发 macOS 听写，支持中文/长文本稳定粘贴到 Electron、Chrome、微信、终端等所有应用。
- **⚡ 移动端极速切屏**：macOS 被控端缓存 `SCShareableContent` 免去每次切屏全量枚举系统窗口；Android 切屏即时请求 IDR 关键帧；iOS 切屏无黑屏闪烁。
- **📱 移动端操作体验全面升级**：
  - 底部可折叠浮动快捷操作栏（键盘 / 鼠标 / 仅观看 / 剪贴板 / 一键切屏 / 旋转 / 更多）。
  - **点击远程文本框自动弹出系统输入法**（监听远端 I 型光标变化，支持 Android & iOS）。
  - **整屏联动旋转**：点击「旋转」时整个界面（画面 + 底部快捷栏 + 菜单）同步横竖屏切换。
  - 修复 Android 密码输入弹窗键盘卡住问题；按设备记住远程竖屏偏好。
- **🔄 独立自建 OTA 与在线状态优化**：首页顶部新增「检查更新」一键按钮，支持 Ed25519 签名校验的自建 OTA 更新；缩短在线状态刷新周期（10s / 25s），离线设备及时变灰。
- **🎨 瑞士陶瓷白新视觉**：全端（macOS / Windows / Android / iOS）统一更换极简陶瓷白图标与精简纯 ID 连接界面。

---

## 📸 产品截图

> 提示：你可将本地实拍截图放入 `docs/images/`（如 `yundesk-desktop.png`、`yundesk-dual-screen.png`、`yundesk-mobile.png`）并在此展示。

| 桌面端主界面 / 视觉图标 |
| :---: |
| <img src="docs/images/yundesk-logo.png" width="160" alt="YunDesk Icon" /> |

---

## 🚀 独立自建部署指南（零依赖第三方节点）

本公开仓库已彻底移除所有私有服务器 IP、证书与签名密钥，你可以 100% 部署在自己的服务器上。

### 1. 克隆代码（含子模块）
```bash
git clone --recursive https://github.com/AiyaFun/yundesk-public.git
cd yundesk-public
```

### 2. 部署你自己的信令与 TURN 服务端
准备一台有公网 IP 的 Linux 服务器，开放以下端口：
- `9099/TCP`：信令服务（`crossdesk_server`）
- `3478/TCP+UDP`：STUN / TURN（`coturn`）
- `50000-60000/UDP`：TURN 媒体中继端口段
- `9098/TCP`（可选）：自建 OTA 更新静态文件服务

服务端部署方式可直接参考上游项目：[kunkundi/crossdesk-server](https://github.com/kunkundi/crossdesk-server)（推荐原生 `systemd` 或 Docker 部署，配置你自己的公网 IP 与 `COTURN_AUTH_SECRET`）。

### 3. 将客户端指向你的服务器
在项目根目录将占位符 `your-server.example.com` 全局替换为你自己的服务器 IP 或域名：
```bash
# macOS
grep -rl "your-server.example.com" apps/ | xargs sed -i '' 's/your-server.example.com/你的服务器IP或域名/g'

# Linux
grep -rl "your-server.example.com" apps/ | xargs sed -i 's/your-server.example.com/你的服务器IP或域名/g'
```
> 可选：如需修改应用包名，可全局替换 `cn.iyunci.yundesk` 为你自己的 Bundle ID。

### 4. 编译各平台客户端

- **macOS (`arm64`)**：
  ```bash
  xmake f -p macosx -a arm64 -m release --CROSSDESK_VERSION=2.0.7 --target_minver=14.0 -y
  xmake build crossdesk
  ./apps/desktop/scripts/macos/pkg_arm64.sh 2.0.7
  ```
- **Windows (`x64`)**：
  ```powershell
  xmake f -p windows -a x64 -m release --CROSSDESK_VERSION=2.0.7 --CROSSDESK_PORTABLE=false --USE_CUDA=false -y
  xmake b -y crossdesk
  ./apps/desktop/scripts/windows/pkg.ps1 -Version 2.0.7 -Arch x64
  ```
- **Android (`arm64`)**：
  ```bash
  cd apps/android
  ./gradlew --no-daemon :app:assembleRelease
  ./gradlew --stop
  # 使用你自己的 keystore 进行 zipalign + apksigner 签名即可
  ```
- **iOS**：
  使用 Xcode 打开 `apps/ios/CrossDeskMobile.xcodeproj`，选择你自己的 Apple Developer Team 编译安装。

---

## 📜 开源协议与合规声明

- 本项目遵循 **[GNU General Public License v3.0 (GPL-3.0-only)](LICENSE)** 协议开源，与原项目 [CrossDesk](https://github.com/kunkundi/crossdesk) 保持完全一致。
- 原始代码版权归原作者 **DI JUNKUN (`kunkundi`)** 及 CrossDesk 贡献者所有，所有原始版权声明均已完整保留。
- 任何基于本项目的再分发或二次修改，亦须遵守 GPL-3.0 协议并公开对应源代码。
