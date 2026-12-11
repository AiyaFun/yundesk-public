<div align="center">

> [!IMPORTANT]
> **Windows 安装重要提示**：请务必将 YunDesk **安装在纯英文目录下**（例如 `C:\Program Files\YunDesk` 或 `D:\YunDesk`），同时安装包/便携版解压路径也请使用**纯英文路径**，避免因中文或特殊字符路径导致安装失败或运行异常。
  <img src="docs/images/yundesk-logo.png" width="120" height="120" alt="YunDesk Logo" />
  <h1>YunDesk</h1>
  <p><strong>轻量、极速、100% 独立自建的跨平台远程桌面</strong></p>
  <p>基于开源神作 <a href="https://github.com/kunkundi/crossdesk">CrossDesk</a>（GPL-3.0）二次开发与体验增强</p>
  <p><a href="README.md">English</a> · <a href="README_ZH.md">简体中文</a> · <a href="README_JA.md">日本語</a> · <a href="README_RU.md">Русский</a></p>
  <p>
    <a href="https://github.com/AiyaFun/yundesk-public/releases/latest"><img src="https://img.shields.io/badge/%E4%B8%8B%E8%BD%BD%E5%AE%89%E8%A3%85%E5%8C%85-Latest%20Release-2563EB?style=flat-square" alt="下载安装包" /></a>
    <img src="https://img.shields.io/badge/platform-macOS%20%7C%20Windows%20%7C%20Linux%20ARM64%20%7C%20Android%20%7C%20iOS-2563EB?style=flat-square" alt="Platforms" />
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

### 桌面端主界面
<p align="center">
  <img src="docs/images/desktop-main-zh.png" width="760" alt="云桌桌面端主界面，含设备 ID 与近期连接" />
</p>

<details>
<summary>查看中继开关和画质设置</summary>

**服务器中继开关** · 「设置 → 常规 → 网络连接」中可关闭服务器中继。

<img src="docs/images/desktop-settings-network-zh.png" width="660" alt="服务器中继开关" />

**远控画质设置** · 从远控工具栏调整分辨率、画质和帧率。

<img src="docs/images/desktop-stream-video-settings-zh.png" width="660" alt="远控画质设置" />

</details>

### Android 首页
<p align="center">
  <img src="docs/images/yundesk-android-home.png" width="250" alt="云桌 Android 首页，离线演示" />
</p>

---

## ✨ 相比原作者 CrossDesk 的核心优化与修改一览

在保留上游 `MiniRTC` 核心与跨平台架构的基础上，YunDesk 针对高频远程办公痛点做了以下实用增强与修复：

> **2.2.8 新增** · macOS 界面连续 30 秒无响应可由看门狗自动重启，手机远控快捷栏可拖动。详见 [看门狗机制与启用方法](docs/YUNDESK-WATCHDOG.md)。

> **2.2.7 新增** — 在「设置 → 常规 → 网络连接」管理服务器中继。远控窗口显示当前线路，便于判断是局域网连接、直连还是中继。

| 模块 | 相对原版 CrossDesk 的优化与修改内容 |
| :--- | :--- |
| **连接线路与中继** | 中继可为新连接关闭。双方支持时，中继会话建立后继续探测直连，找到可用线路便自动切换。 |
| **无屏 Mac 竖屏** | 自动虚拟屏支持横竖切换，优先保留刷新率。实际可选尺寸取决于 macOS 提供的显示模式。 |
| **原始分辨率** | 独立远控窗口请求原始分辨率，高分辨率手机默认推荐高画质。 |
| **拖拽传文件** | 文件拖进远控画面即可发送。落点识别不到远端文件夹时，写入远端默认接收目录。 |
| **🎙️ 语音/中文实时直传浮条 + 硬件级自定义快捷键** | 新增 macOS **Apple HUD 深色毛玻璃胶囊浮条**（`v2.2.5` 文字与 `Esc` 键帽精确垂直居中）：选词/说完后 `220ms` 自动直输远程聚焦文本框，**无需手动点「发送」**；支持 `Option` 单次快说自动关闭，以及设置页原生 AppKit `CGKeyCode` **硬件级自由录键**，彻底避开 macOS 系统快捷键冲突。Android 键盘栏同步内置「直发」中文/语音输入条。 |
| **📱 远程竖屏状态保留与自动记忆** | 断开或退出远程会话时**不再强行把被控 Mac 翻回横屏**，保留原先的竖屏方案；桌面端与 Android 端均按设备自动记住上次横竖屏选择，下次连上默认沿用。 |
| **🖥️ 同窗左右 50% / 50% 双屏同控与指针修复** | 在单个远控窗口内左右并排实时操控两块远程显示器（8ms 悬停节流 + 先缩放再渲染降 CPU/内存），并修复 Slint 默认居中导致的左屏指针右偏 25% 问题。 |
| **💾 双向文件传输 + 外接硬盘 / NAS 挂载浏览** | 升级被控端 `@roots` 根目录枚举：桌面端「磁盘」与 Android 端「文件」均支持直接浏览外接硬盘和 NAS（macOS `/Volumes/*`、Linux/DGX Spark `/mnt/*` 与 `/media/*`、Windows 全盘符含映射网络盘）。Android 端新增完整远程文件浏览器与**多选批量上传/下载**。 |
| **🪟 Windows 免安装便携版 + 元数据规范化** | 除 NSIS 安装包外同步构建 **Windows 绿色便携 `.zip`**（解压直接运行 `YunDesk.exe`，绕过杀软对安装临时目录的拦截），并规范化 Windows 文件属性（`CompanyName = YunDesk`、`OriginalFilename = YunDesk.exe`）。 |
| **🚀 NVIDIA DGX Spark（Linux ARM64 + CUDA）** | 新增 Linux ARM64 + CUDA 硬件加速构建工作流与 `.deb` 打包（含 XFCE 虚拟桌面），原生适配 NVIDIA DGX Spark。 |
| **⚡ 移动端极速切屏与交互打磨** | macOS 缓存 `SCShareableContent` 免重复枚举、Android 切屏即时请求 IDR 关键帧、iOS 无黑屏闪烁；可折叠底部快捷栏、点远程文本框自动弹输入法；在线状态刷新缩短至 `10s / 25s`。 |
| **🎨 瑞士陶瓷白视觉、自建 OTA 与隐私声明** | 全端统一陶瓷白极简图标与纯 ID 界面、首页一键「检查更新」（支持 Ed25519 签名自建 OTA），以及完全自托管版中英双语隐私政策（`PRIVACY.md`）。 |

---

## 🤖 一键 / AI 自建私有服务端 + 桌面端/移动端全套安装指引

> **重要说明**：YunDesk **不提供任何公共/共享中转服务器**，所有安装包默认不绑定任何云节点。请先在自己的 Debian / Ubuntu amd64 云服务器（需使用 systemd）部署私有服务端，再把客户端装到电脑和手机上，在客户端的服务器设置填入 `<你的服务器IP>` 与端口 `9099` 即可使用！

### 方式一：服务器一行命令直接装（Debian / Ubuntu `amd64`，原生 systemd，免 Docker）
```bash
curl -fsSL https://raw.githubusercontent.com/AiyaFun/yundesk-public/main/deploy/install-yundesk-server.sh | sudo bash -s -- <你的服务器公网IP>
```

### 方式二：直接复制发给 AI 助手（Claude Code / Antigravity / Qiao / Codex）全自动部署 + 安装桌面端与移动端

支持 Debian / Ubuntu amd64 + systemd。可直接使用 [Qiao 一键部署指南](docs/YUNDESK-AI-DEPLOY.md) 中的提示词，并按平台检查可下载的安装包。
````markdown
请帮我在 Linux 云服务器（`root@<你的服务器公网IP>`）上部署私有 YunDesk 服务端，并指导/帮我把 YunDesk 客户端安装到桌面端和移动端：

### 第一步：部署私有服务端
1. SSH 登录 `root@<你的服务器公网IP>` 执行官方一键安装脚本：
   `curl -fsSL https://raw.githubusercontent.com/AiyaFun/yundesk-public/main/deploy/install-yundesk-server.sh | sudo bash -s -- <你的服务器公网IP>`
2. 检查 `yundesk-server`（`9099/TCP`）与 `coturn`（`3478/TCP+UDP`、`50000-60000/UDP`）是否已正常运行监听（`systemctl status yundesk-server coturn` 和 `ss -tulpn`）。
3. 提醒我在云厂商防火墙放行 `9099/TCP`、`3478/TCP+UDP`、`50000-60000/UDP`。

### 第二步：把软件安装到桌面端和移动端（从 https://github.com/AiyaFun/yundesk-public/releases/latest 下载最新版）
4. **macOS（Apple Silicon）**：下载 `yundesk-macos-arm64-v*.pkg` 双击安装（或终端执行 `sudo installer -pkg yundesk-macos-arm64-v*.pkg -target /`），打开后引导我在「系统设置 → 隐私与安全性」授予 **屏幕录制** 和 **辅助功能** 权限。
5. **Windows（x64）**：下载 `yundesk-win-x64-*.exe` 安装；如果杀毒软件拦截安装程序，直接下载绿色免安装版 `yundesk-win-x64-portable-*.zip` 解压后运行 `YunDesk.exe`。
6. **Linux / NVIDIA DGX Spark（ARM64）**：下载 `yundesk-linux-arm64-*.deb`，执行 `sudo apt install ./yundesk-linux-arm64-*.deb`。
7. **Android 手机/平板**：在手机浏览器直接下载安装 `yundesk-android-arm64-v*.apk`（或电脑连 USB 执行 `adb install -r yundesk-android-arm64-v*.apk`）。
8. **iOS（iPhone / iPad）**：拉取仓库后用 Xcode 打开 `apps/ios/CrossDeskMobile.xcodeproj` 编译安装到真机。

### 第三步：全端配置私有服务器并验证联通
9. 逐步引导我在每台桌面端和移动端打开 **YunDesk → 设置 → 服务器**，填入服务器地址 `<你的服务器公网IP>`、端口 `9099` 并保存，确认首页获取到设备 ID 且在线后完成一次连接测试。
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
3. **替换为你的服务器地址**（可选；也可直接编译后在软件「设置 → 服务器」里填写）：
   ```bash
   # macOS
   grep -rl "your-server.example.com" apps/ | xargs sed -i '' 's/your-server.example.com/你的服务器IP或域名/g'
   # Linux
   grep -rl "your-server.example.com" apps/ | xargs sed -i 's/your-server.example.com/你的服务器IP或域名/g'
   ```
4. **编译客户端**：
   - **macOS (`arm64`)**：`xmake f -p macosx -a arm64 -m release --CROSSDESK_VERSION=2.2.8 --target_minver=14.0 -y && xmake build crossdesk && ./apps/desktop/scripts/macos/pkg_arm64.sh 2.2.8`
   - **Windows (`x64`)**：`xmake f -p windows -a x64 -m release --CROSSDESK_VERSION=2.2.8 --CROSSDESK_PORTABLE=false --USE_CUDA=false -y && xmake b -y crossdesk && ./apps/desktop/scripts/windows/pkg.ps1 -Version 2.2.8 -Arch x64`
   - **Android (`arm64`)**：`cd apps/android && ./gradlew --no-daemon :app:assembleRelease -PcrossdeskVersionName=2.2.8 -PcrossdeskVersionCode=20208 && ./gradlew --stop`
   - **iOS**：用 Xcode 打开 `apps/ios/CrossDeskMobile.xcodeproj` 编译。

---

## 📜 开源协议与合规声明

本项目遵循 **[GNU General Public License v3.0 (GPL-3.0-only)](LICENSE)**，与原项目 [CrossDesk](https://github.com/kunkundi/crossdesk) 保持一致，完整保留原作者 **DI JUNKUN (`kunkundi`)** 及贡献者的版权声明。

## 🚀 支持 NVIDIA DGX Spark（Linux ARM64）

YunDesk 原生支持 **NVIDIA DGX Spark**（Grace ARM64 + Blackwell GPU，Ubuntu ARM64 / Wayland & X11），内置 **CUDA 硬件编解码加速**：

- 从 [GitHub Releases](https://github.com/AiyaFun/yundesk-public/releases) 下载 `yundesk-linux-arm64-*-spark.deb`
- 在 DGX Spark 上一键安装：
  ```bash
  sudo apt install ./yundesk-linux-arm64-*.deb
  ```
- 同时支持 **Windows x64**（安装版 + 免安装便携版）、**macOS Apple Silicon**、**Android（支持双向文件浏览与外接硬盘/NAS 传输）**、**iOS** 与 **鸿蒙**。
