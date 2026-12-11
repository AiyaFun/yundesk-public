<div align="center">

> [!IMPORTANT]
> **Windows Installation Requirement**: Please install YunDesk (and place the installer / portable folder) in an **ASCII-only (English) directory path** (e.g. `C:\Program Files\YunDesk` or `D:\YunDesk`). Non-ASCII / Chinese characters in the installation or installer path may cause NSIS temp-file or runtime path issues.
  <img src="docs/images/yundesk-logo.png" width="120" height="120" alt="YunDesk Logo" />
  <h1>YunDesk</h1>
  <p><strong>Lightweight, ultra-fast, 100% self-hostable cross-platform remote desktop</strong></p>
  <p>Built on the extraordinary open-source project <a href="https://github.com/kunkundi/crossdesk">CrossDesk</a> (GPL-3.0)</p>
  <p><a href="README.md">English</a> · <a href="README_ZH.md">简体中文</a> · <a href="README_JA.md">日本語</a> · <a href="README_RU.md">Русский</a></p>
  <p>
    <a href="https://github.com/AiyaFun/yundesk-public/releases/latest"><img src="https://img.shields.io/badge/Download-Latest%20Release-2563EB?style=flat-square" alt="Download" /></a>
    <img src="https://img.shields.io/badge/platform-macOS%20%7C%20Windows%20%7C%20Linux%20ARM64%20%7C%20Android%20%7C%20iOS-2563EB?style=flat-square" alt="Platforms" />
    <img src="https://img.shields.io/badge/license-GPL--3.0--only-10B981?style=flat-square" alt="License: GPL-3.0-only" />
    <img src="https://img.shields.io/badge/upstream-kunkundi%2Fcrossdesk-F59E0B?style=flat-square" alt="Upstream: CrossDesk" />
  </p>
</div>

---

## 🙏 Huge Respect & Gratitude to CrossDesk (`@kunkundi`)

> **YunDesk is proudly built upon [kunkundi/crossdesk](https://github.com/kunkundi/crossdesk), created by DI JUNKUN ([@kunkundi](https://github.com/kunkundi)).**

Massive respect and heartfelt thanks to [@kunkundi](https://github.com/kunkundi) for building and open-sourcing one of the finest cross-platform remote desktop projects on GitHub:
- **World-class `MiniRTC` core**: Ultra-low latency, hardware-accelerated capture & codec pipelines (macOS ScreenCaptureKit / VideoToolbox, Windows WGC / DXGI, Android MediaCodec) that rival commercial remote desktop products.
- **Clean, rock-solid multi-platform architecture**: Native C++ + Slint desktop UI paired with native Android and iOS clients — thoughtfully structured and a joy to extend.
- **Generous open-source spirit**: Releasing the full stack under GPL-3.0 empowers developers worldwide to run private, self-hosted remote desktops without vendor lock-in.

👉 **If you enjoy YunDesk, please star the original upstream project first ⭐⭐⭐:**
**[https://github.com/kunkundi/crossdesk](https://github.com/kunkundi/crossdesk)**

---

## 📸 Product Showcase

### Desktop Home
<p align="center">
  <img src="docs/images/desktop-main-en.png" width="760" alt="YunDesk desktop home with device ID and recent connections" />
</p>

<details>
<summary>See relay and video settings</summary>

**Server relay** · Find the relay switch in Settings → General → Network.

<img src="docs/images/desktop-settings-network-en.png" width="660" alt="Server relay" />

**Remote video settings** · Adjust resolution, quality, and frame rate from the session toolbar.

<img src="docs/images/desktop-stream-video-settings-en.png" width="660" alt="Remote video settings" />

</details>

### Android Home
<p align="center">
  <img src="docs/images/yundesk-android-home.png" width="250" alt="YunDesk Android home in an offline demo" />
</p>

---

## ✨ Enhancements & Modifications over Upstream CrossDesk

Compared to upstream `kunkundi/crossdesk`, YunDesk adds focused workflow enhancements and bug fixes for daily multi-device remote work:

> **New in 2.2.8** · The macOS watchdog can restart a stalled interface after 30 seconds. Drag the remote toolbar on mobile. See [watchdog design and setup](docs/YUNDESK-WATCHDOG.md).

> **New in 2.2.7** — Manage server relay under **Settings → General → Network**. The session shows whether it is using the local network, a direct connection, or a relay.

| Area | What YunDesk Changed / Optimized |
| :--- | :--- |
| **Connection type and relay** | Disable server relay for new sessions. When both peers support it, a relayed session can switch automatically to an available direct connection. |
| **Headless Mac portrait mode** | The automatic virtual display can switch between landscape and portrait and keeps its refresh rate when available. macOS determines the available modes. |
| **Original-resolution remote view** | Standalone sessions request the original resolution. High-resolution phones recommend High quality by default. |
| **Drag-and-drop file transfer** | Drop files onto the remote screen. If YunDesk cannot detect a target folder at the drop point, it uses the remote receive folder. |
| **🎙️ Direct Voice & IME Input + Custom Hardware Hotkey** | Replaced manual copy/paste with a sleek **Apple HUD dark frosted-glass floating capsule** on macOS (`v2.2.5`, vertically centered text & `Esc` keycap). Committed Chinese IME / voice dictation auto-streams directly into the remote focused text box after `220ms` (no "Send" button click required). Supports `Option` (one-shot speak & auto-close) and a **native AppKit `CGKeyCode` hardware shortcut recorder** in Settings so you can bind any conflict-free hotkey. Android adds an inline `"直发"` IME/voice draft bar inside the keyboard toolbar. |
| **📱 Remote Portrait Persistence** | Disconnecting or logging out no longer forcibly resets a remote Mac back to landscape. Both Desktop and Android remember your last per-device portrait/landscape choice and automatically restore it on reconnect. |
| **🖥️ 50/50 Dual-Screen Split View & Pointer Alignment** | View and interact with two remote monitors side-by-side inside a single session window (8 ms mouse hover coalescing + pre-scaled rendering). Fixed Slint default horizontal centering that caused a 25% right pointer offset in the left split pane. |
| **💾 Bidirectional File Transfer + External Drives & NAS** | Upgraded host `@roots` enumeration to expose external disks and mounted NAS volumes across all OSes: `/Volumes/*` on macOS, `/mnt/*`, `/media/*`, `/run/media/*` on Linux/DGX Spark, and all `A:\–Z:\` (including mapped network drives) on Windows. Added full **Android Remote File Browser** with multi-select batch upload & download. |
| **🪟 Windows Portable ZIP & Clean Metadata** | Added a ready-to-run **Windows portable `.zip`** alongside the NSIS installer to bypass antivirus temp-folder locks, and updated Windows binary metadata (`CompanyName = YunDesk`, `OriginalFilename = YunDesk.exe`). |
| **🚀 NVIDIA DGX Spark (Linux ARM64 + CUDA)** | Added dedicated Linux ARM64 + CUDA build workflow and `.deb` packaging (including XFCE virtual desktop) for NVIDIA DGX Spark (Grace ARM64 + Blackwell). |
| **⚡ Mobile Ergonomics & Instant Display Switching** | Cached `SCShareableContent` on macOS host, immediate IDR keyframe request on Android display switch, collapsible bottom quick-action dock, auto IME popup on I-beam cursor, and faster online/offline presence refresh (`10s / 25s`). |
| **🎨 Unified Branding, Ed25519 OTA & Privacy Policy** | Swiss Ceramic White UI theme, one-click Home "Check Updates" with Ed25519 self-hosted OTA support, and bilingual self-hosted Privacy Policy (`PRIVACY.md`). |

---

## 🤖 One-Click / AI Self-Hosted Deployment + Client Installation Guide

> **Important**: YunDesk **does NOT include any public or shared cloud server**. Deploy your own private YunDesk server on any Linux VPS (1C1G / 2C2G Debian or Ubuntu) in ~1 minute, then install the desktop & mobile apps and point them to `<YOUR_VPS_IP>:9099`.

### Option 1: One-Line Server Command (Debian / Ubuntu `amd64`)
```bash
curl -fsSL https://raw.githubusercontent.com/AiyaFun/yundesk-public/main/deploy/install-yundesk-server.sh | sudo bash -s -- <YOUR_VPS_IP>
```

### Option 2: Paste into Your AI Assistant (Claude Code / Antigravity / Qiao / Codex) — Full Server + Desktop & Mobile Setup

The installer supports Debian or Ubuntu on amd64 with systemd. The [Qiao deployment guide](docs/YUNDESK-AI-DEPLOY.md) includes a copyable prompt and platform-specific download checks.
````markdown
Help me deploy my private YunDesk server on my Linux VPS (`root@<YOUR_VPS_IP>`) AND install YunDesk on my desktop & mobile devices:

### Step 1: Deploy the Self-Hosted Server
1. SSH into `root@<YOUR_VPS_IP>` and run the official YunDesk one-click installer:
   `curl -fsSL https://raw.githubusercontent.com/AiyaFun/yundesk-public/main/deploy/install-yundesk-server.sh | sudo bash -s -- <YOUR_VPS_IP>`
2. Verify `yundesk-server` (`9099/TCP`) and `coturn` (`3478/TCP+UDP`, `50000-60000/UDP`) are running (`systemctl status yundesk-server coturn` and `ss -tulpn`).
3. Remind me to open `9099/TCP`, `3478/TCP+UDP`, and `50000-60000/UDP` in my cloud firewall.

### Step 2: Install YunDesk on Desktop & Mobile (from https://github.com/AiyaFun/yundesk-public/releases/latest)
4. **macOS (Apple Silicon)**: Download `yundesk-macos-arm64-v*.pkg`, install to `/Applications/YunDesk.app` (`sudo installer -pkg ... -target /` or double-click), then guide me to grant **Screen Recording** and **Accessibility** permissions in System Settings → Privacy & Security.
5. **Windows (x64)**: Download `yundesk-win-x64-*.exe` (installer) OR `yundesk-win-x64-portable-*.zip` (extract & run `YunDesk.exe` directly with zero installation, recommended if antivirus blocks NSIS).
6. **Linux / NVIDIA DGX Spark (ARM64)**: Download `yundesk-linux-arm64-*.deb` and install via `sudo apt install ./yundesk-linux-arm64-*.deb`.
7. **Android**: Download `yundesk-android-arm64-v*.apk` on the phone (or install over USB via `adb install -r yundesk-android-arm64-v*.apk`).
8. **iOS**: Clone the repo and build `apps/ios/CrossDeskMobile.xcodeproj` to my iPhone via Xcode.

### Step 3: Connect All Devices to My Private Server
9. Walk me through opening **YunDesk → Settings → Server** on every desktop & mobile client, entering Server IP `<YOUR_VPS_IP>` and Port `9099`, saving, and verifying both devices show online with a Device ID.
````

---

## 🚀 Manual Self-Hosted Build Guide

This public repository contains **zero hardcoded personal servers, keys, or secrets**.

1. **Clone with submodules**:
   ```bash
   git clone --recursive https://github.com/AiyaFun/yundesk-public.git
   cd yundesk-public
   ```
2. **Deploy your own signaling + TURN server** (open `9099/TCP`, `3478/TCP+UDP`, `50000-60000/UDP`, optional `9098/TCP` for OTA) using [kunkundi/crossdesk-server](https://github.com/kunkundi/crossdesk-server).
3. **Point clients to your server** (optional if you prefer pre-baking your IP instead of entering it in Settings):
   ```bash
   # macOS
   grep -rl "your-server.example.com" apps/ | xargs sed -i '' 's/your-server.example.com/YOUR_SERVER_IP/g'
   # Linux
   grep -rl "your-server.example.com" apps/ | xargs sed -i 's/your-server.example.com/YOUR_SERVER_IP/g'
   ```
4. **Build clients**:
   - **macOS (`arm64`)**: `xmake f -p macosx -a arm64 -m release --CROSSDESK_VERSION=2.2.8 --target_minver=14.0 -y && xmake build crossdesk && ./apps/desktop/scripts/macos/pkg_arm64.sh 2.2.8`
   - **Windows (`x64`)**: `xmake f -p windows -a x64 -m release --CROSSDESK_VERSION=2.2.8 --CROSSDESK_PORTABLE=false --USE_CUDA=false -y && xmake b -y crossdesk && ./apps/desktop/scripts/windows/pkg.ps1 -Version 2.2.8 -Arch x64`
   - **Android (`arm64`)**: `cd apps/android && ./gradlew --no-daemon :app:assembleRelease -PcrossdeskVersionName=2.2.8 -PcrossdeskVersionCode=20208 && ./gradlew --stop`
   - **iOS**: Open `apps/ios/CrossDeskMobile.xcodeproj` in Xcode.

---

## 📜 License

Licensed under **[GNU General Public License v3.0 (GPL-3.0-only)](LICENSE)**, identical to upstream [CrossDesk](https://github.com/kunkundi/crossdesk). All original copyright notices by **DI JUNKUN (`kunkundi`)** and contributors are preserved intact.

## 🚀 NVIDIA DGX Spark (Linux ARM64) Support

YunDesk natively supports **NVIDIA DGX Spark** (Grace ARM64 + Blackwell GPU, Ubuntu ARM64 / Wayland & X11) with **CUDA hardware-accelerated encoding/decoding**:

- Download `yundesk-linux-arm64-*-spark.deb` from [GitHub Releases](https://github.com/AiyaFun/yundesk-public/releases)
- Install on DGX Spark:
  ```bash
  sudo apt install ./yundesk-linux-arm64-*.deb
  ```
- Also supports **Windows x64** (installer + portable `.zip`), **macOS Apple Silicon**, **Android**, **iOS**, and **HarmonyOS**.
