<div align="center">
  <img src="docs/images/yundesk-logo.png" width="120" height="120" alt="YunDesk Logo" />
  <h1>YunDesk</h1>
  <p><strong>轻量、极速、100% 独立自建的跨平台远程桌面</strong></p>
  <p>基于开源神作 <a href="https://github.com/kunkundi/crossdesk">CrossDesk</a>（GPL-3.0）二次开发与体验增强</p>
  <p><a href="README.md">English</a> · <a href="README_ZH.md">简体中文</a> · <a href="README_JA.md">日本語</a> · <a href="README_RU.md">Русский</a></p>
  <p>
    <a href="https://github.com/AiyaFun/yundesk-public/releases/latest"><img src="https://img.shields.io/badge/%E4%B8%8B%E8%BD%BD%E5%AE%89%E8%A3%85%E5%8C%85-v2.0.12%20Releases-2563EB?style=flat-square" alt="下载安装包" /></a>
    <img src="https://img.shields.io/badge/platform-macOS%20%7C%20Windows%20%7C%20Android%20%7C%20iOS-2563EB?style=flat-square" alt="Platforms" />
    <img src="https://img.shields.io/badge/license-GPL--3.0--only-10B981?style=flat-square" alt="License: GPL-3.0-only" />
    <img src="https://img.shields.io/badge/upstream-kunkundi%2Fcrossdesk-F59E0B?style=flat-square" alt="Upstream: CrossDesk" />
  </p>
</div>

---

## 🙏 致敬与特别鸣谢（原项目 CrossDesk）

> **本项目（YunDesk）完全基于开源项目 [kunkundi/crossdesk](https://github.com/kunkundi/crossdesk)（作者：DI JUNKUN / `@kunkundi`）进行二次开发与定制。**

在这里必须**狠狠夸赞并由衷致敬原项目作者 [@kunkundi](https://github.com/kunkundi)**！

- **超硬核的底层自研实力**：CrossDesk 自研的 `MiniRTC` 传输引擎在画质、延迟、硬件编解码（macOS VideoToolbox / ScreenCaptureKit、Windows WGC / DXGI、Android MediaCodec）和跨平台一致性上极其扎实，体验直追商业软件。
- **优雅的跨端工程架构**：用一套清晰克制的 C++ / Slint / 原生移动端子工程同时覆盖 macOS、Windows、Linux、Android、iOS，代码结构干净，二次开发非常顺手。
- **无私的开源精神**：作者将如此高质量的跨平台远程桌面完整开源，让个人和团队都能拥有真正可控、低延迟、可私有化部署的远控方案。

👉 **如果你喜欢 YunDesk，请务必先去给原项目点一个大大的 Star ⭐⭐⭐：**
**[https://github.com/kunkundi/crossdesk](https://github.com/kunkundi/crossdesk)**

---

## 📸 产品界面展示

### 桌面端主界面 & 同窗左右 50%/50% 双屏并排
<p align="center">
  <img src="docs/images/yundesk-desktop-showcase.svg" width="100%" alt="YunDesk 桌面端与双屏展示" />
</p>

### 移动端（Android & iOS）首页 & 底部快捷操作栏
<p align="center">
  <img src="docs/images/yundesk-mobile-showcase.svg" width="100%" alt="YunDesk 移动端展示" />
</p>

---

## ✨ 相比原版的主要体验增强（YunDesk 定制，2026-12）

- **🖥️ 同窗左右 50% / 50% 并排双屏**：无需弹出新窗口，在同一个远控窗口内左右并排同时操作两块屏幕；右侧屏幕支持鼠标悬停实时跟随（8ms 节流合并）与直接点击，先缩放再处理大幅降 CPU/内存。
- **🎙️ macOS 零点击语音输入与听写桥接**：远程画面按 `Option` 自动唤起原生输入桥接，点 ⌨️ 图标直接唤起 macOS 听写，支持中文稳定粘贴到所有应用。
- **⚡ 移动端极速切屏**：macOS 被控端缓存 `SCShareableContent` 免重复枚举；Android 切屏即时请求 IDR 关键帧；iOS 切屏无黑屏闪烁。
- **📱 移动端操作体验全面升级**：底部可折叠快捷操作栏、点击远程文本框自动弹出系统输入法、整屏联动旋转、修复安卓密码弹窗输入法卡顿。
- **🔄 独立自建 OTA 与在线状态优化**：首页顶部新增「检查更新」一键按钮，支持 Ed25519 签名自建 OTA；在线状态刷新缩短至 10s/25s。
- **🎨 瑞士陶瓷白新视觉**：全端统一极简陶瓷白图标与纯 ID 极简界面。

---

## 🤖 一键 / AI 自建 YunDesk 私有服务端（约 1 分钟搞定）

> **重要说明**：YunDesk **不提供任何公共/共享中转服务器**，所有安装包默认不绑定任何云节点。请先在自己的 Linux 云服务器（任意 1核1G / 2核2G Debian / Ubuntu 轻量服务器即可）部署私有服务端，然后打开客户端 **设置 → 服务器**，填入你的服务器 IP 和端口 `9099` 即可使用！

### 方式一：服务器一行命令直接装（Debian / Ubuntu `amd64`，原生 systemd，免 Docker）
```bash
curl -fsSL https://raw.githubusercontent.com/AiyaFun/yundesk-public/main/deploy/install-yundesk-server.sh | sudo bash -s -- <你的服务器公网IP>
```

### 方式二：直接复制发给 AI 助手全自动部署（Claude Code / Qiao / Antigravity / Codex）
````markdown
请帮我在我的 Linux 云服务器（`root@<你的服务器公网IP>`）上一键部署私有 YunDesk 服务端：
1. 登录服务器执行 YunDesk 官方一键安装脚本：
   `curl -fsSL https://raw.githubusercontent.com/AiyaFun/yundesk-public/main/deploy/install-yundesk-server.sh | sudo bash -s -- <你的服务器公网IP>`
2. 检查 `yundesk-server`（`9099/TCP`）和 `coturn`（`3478/TCP+UDP`、`50000-60000/UDP`）是否均已正常运行并监听端口（`systemctl status yundesk-server coturn` 与 `ss -tulpn`）。
3. 提醒我在云厂商防火墙放行上述端口，并把填入 YunDesk 客户端「设置 → 服务器」的地址与端口（`9099`）发给我。
````
---

## 🚀 手动自建与源码编译指南

本公开仓库**不含任何私有服务器地址、证书或密钥**，可 100% 独立部署：

1. **拉取源码（含子模块）**：
   ```bash
   git clone --recursive https://github.com/AiyaFun/yundesk-public.git
   cd yundesk-public
   ```
2. **部署自己的信令与 TURN 服务端**（开放 `9099/TCP`、`3478/TCP+UDP`、`50000-60000/UDP`，可选 `9098/TCP` OTA），参考上游 [kunkundi/crossdesk-server](https://github.com/kunkundi/crossdesk-server)。
3. **替换为你的服务器地址**：
   ```bash
   # macOS
   grep -rl "your-server.example.com" apps/ | xargs sed -i '' 's/your-server.example.com/你的服务器IP或域名/g'
   # Linux
   grep -rl "your-server.example.com" apps/ | xargs sed -i 's/your-server.example.com/你的服务器IP或域名/g'
   ```
4. **编译客户端**：
   - **macOS (`arm64`)**：`xmake f -p macosx -a arm64 -m release --CROSSDESK_VERSION=2.0.7 --target_minver=14.0 -y && xmake build crossdesk && ./apps/desktop/scripts/macos/pkg_arm64.sh 2.0.7`
   - **Windows (`x64`)**：`xmake f -p windows -a x64 -m release --CROSSDESK_VERSION=2.0.7 --CROSSDESK_PORTABLE=false --USE_CUDA=false -y && xmake b -y crossdesk && ./apps/desktop/scripts/windows/pkg.ps1 -Version 2.0.7 -Arch x64`
   - **Android (`arm64`)**：`cd apps/android && ./gradlew --no-daemon :app:assembleRelease && ./gradlew --stop`
   - **iOS**：用 Xcode 打开 `apps/ios/CrossDeskMobile.xcodeproj` 编译。

---

## 📜 开源协议与合规声明

本项目遵循 **[GNU General Public License v3.0 (GPL-3.0-only)](LICENSE)**，与原项目 [CrossDesk](https://github.com/kunkundi/crossdesk) 保持一致，完整保留原作者 **DI JUNKUN (`kunkundi`)** 及贡献者的版权声明。

## 🚀 支持 NVIDIA DGX Spark（Linux ARM64）与 Windows ARM64

YunDesk 原生支持 **NVIDIA DGX Spark**（Grace ARM64 + Blackwell GPU，Ubuntu ARM64 / Wayland & X11），内置 **CUDA 硬件编解码加速**：

- 从 [GitHub Releases](https://github.com/AiyaFun/yundesk-public/releases) 下载 `yundesk-linux-arm64-*.deb`（或 `.AppImage`）
- 在 DGX Spark 上一键安装：
  ```bash
  sudo apt install ./yundesk-linux-arm64-*.deb
  ```
- 同时支持 **Windows ARM64**（高通骁龙 / Surface / Mac 虚拟机 Win11 ARM）、**Windows x64**（含免安装便携版）、**macOS Apple Silicon**、**Android（支持双向文件浏览与传输）**、**iOS** 与 **鸿蒙**。
