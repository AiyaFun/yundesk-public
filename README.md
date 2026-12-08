<div align="center">
  <img src="docs/images/yundesk-logo.png" width="120" height="120" alt="YunDesk Logo" />
  <h1>YunDesk</h1>
  <p><strong>Lightweight, ultra-fast, 100% self-hostable cross-platform remote desktop</strong></p>
  <p>Built on the extraordinary open-source project <a href="https://github.com/kunkundi/crossdesk">CrossDesk</a> (GPL-3.0)</p>
  <p><a href="README.md">English</a> · <a href="README_ZH.md">简体中文</a> · <a href="README_JA.md">日本語</a> · <a href="README_RU.md">Русский</a></p>
  <p>
    <a href="https://github.com/AiyaFun/yundesk-public/releases/latest"><img src="https://img.shields.io/badge/Download-v2.0.12%20Releases-2563EB?style=flat-square" alt="Download" /></a>
    <img src="https://img.shields.io/badge/platform-macOS%20%7C%20Windows%20%7C%20Android%20%7C%20iOS-2563EB?style=flat-square" alt="Platforms" />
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

### Desktop & In-Window 50/50 Dual-Screen View
<p align="center">
  <img src="docs/images/yundesk-desktop-showcase.svg" width="100%" alt="YunDesk Desktop & Dual-Screen Showcase" />
</p>

### Mobile (Android & iOS) Home & Bottom Quick-Action Dock
<p align="center">
  <img src="docs/images/yundesk-mobile-showcase.svg" width="100%" alt="YunDesk Mobile Showcase" />
</p>

---

## ✨ Key Enhancements in YunDesk (Modified 2026-12)

- **🖥️ In-Window 50%/50% Side-by-Side Dual Screen**: View and interact with two remote monitors side-by-side inside a single session window — right pane supports direct mouse hover (8 ms coalescing) & click control, with pre-scaled rendering for low CPU/RAM.
- **🎙️ macOS Zero-Click Voice & Dictation Bridge**: Press `Option` inside a macOS remote session for instant voice input, or click the ⌨️ toolbar button to trigger native macOS Dictation.
- **⚡ Instant Mobile Display Switching**: macOS host caches `SCShareableContent` (avoiding slow window re-enumeration), Android requests an immediate IDR keyframe, and iOS avoids black-frame flashes.
- **📱 Upgraded Mobile Ergonomics**: Collapsible bottom floating quick-action dock, automatic system IME popup when tapping remote text fields (I-beam cursor), full-screen orientation rotation with dock, and fixed Android password IME focus.
- **🔄 Self-Hosted Ed25519 OTA & Faster Presence**: One-click "Check Updates" on every home screen, plus faster online/offline presence refresh (10s / 25s).
- **🎨 Swiss Ceramic White Theme**: Clean, unified icon and ID-only UI across macOS, Windows, Android, and iOS.

---

## 🤖 One-Click / AI Self-Hosted YunDesk Server Deployment

> **Important**: YunDesk **does NOT include any public or shared cloud server**. Deploy your own private YunDesk server on any Linux VPS (1C1G / 2C2G Debian or Ubuntu) in ~1 minute, then enter your IP & port `9099` in **YunDesk → Settings → Server**.

### Option 1: One-Line Shell Command (Debian / Ubuntu `amd64`)
```bash
curl -fsSL https://raw.githubusercontent.com/AiyaFun/yundesk-public/main/deploy/install-yundesk-server.sh | sudo bash -s -- <YOUR_VPS_IP>
```

### Option 2: Paste into Your AI Coding Assistant (Claude Code / Qiao / Antigravity / Codex)
````markdown
Help me deploy my own private YunDesk server on my Linux VPS (`root@<YOUR_VPS_IP>`):
1. SSH into my server and run the official YunDesk one-click installer:
   `curl -fsSL https://raw.githubusercontent.com/AiyaFun/yundesk-public/main/deploy/install-yundesk-server.sh | sudo bash -s -- <YOUR_VPS_IP>`
2. Verify both `yundesk-server` (`9099/TCP`) and `coturn` (`3478/TCP+UDP`, `50000-60000/UDP`) are active and listening (`systemctl status yundesk-server coturn` and `ss -tulpn`).
3. Remind me which ports to open in my cloud firewall and give me the exact Server IP + Port (`9099`) to enter in the YunDesk app Settings.
````
---

## 🚀 Manual Self-Hosted Deployment & Build Guide

This public repository contains **zero hardcoded personal servers, keys, or secrets**.

1. **Clone with submodules**:
   ```bash
   git clone --recursive https://github.com/AiyaFun/yundesk-public.git
   cd yundesk-public
   ```
2. **Deploy your own signaling + TURN server** (open `9099/TCP`, `3478/TCP+UDP`, `50000-60000/UDP`, optional `9098/TCP` for OTA) using [kunkundi/crossdesk-server](https://github.com/kunkundi/crossdesk-server).
3. **Point clients to your server** (replace `your-server.example.com` with your own IP or domain):
   ```bash
   # macOS
   grep -rl "your-server.example.com" apps/ | xargs sed -i '' 's/your-server.example.com/YOUR_SERVER_IP/g'
   # Linux
   grep -rl "your-server.example.com" apps/ | xargs sed -i 's/your-server.example.com/YOUR_SERVER_IP/g'
   ```
4. **Build clients**:
   - **macOS (`arm64`)**: `xmake f -p macosx -a arm64 -m release --CROSSDESK_VERSION=2.0.7 --target_minver=14.0 -y && xmake build crossdesk && ./apps/desktop/scripts/macos/pkg_arm64.sh 2.0.7`
   - **Windows (`x64`)**: `xmake f -p windows -a x64 -m release --CROSSDESK_VERSION=2.0.7 --CROSSDESK_PORTABLE=false --USE_CUDA=false -y && xmake b -y crossdesk && ./apps/desktop/scripts/windows/pkg.ps1 -Version 2.0.7 -Arch x64`
   - **Android (`arm64`)**: `cd apps/android && ./gradlew --no-daemon :app:assembleRelease && ./gradlew --stop`
   - **iOS**: Open `apps/ios/CrossDeskMobile.xcodeproj` in Xcode.

---

## 📜 License

Licensed under **[GNU General Public License v3.0 (GPL-3.0-only)](LICENSE)**, identical to upstream [CrossDesk](https://github.com/kunkundi/crossdesk). All original copyright notices by **DI JUNKUN (`kunkundi`)** and contributors are preserved intact.

## 🚀 NVIDIA DGX Spark (Linux ARM64) Support

YunDesk natively supports **NVIDIA DGX Spark** (Grace ARM64 + Blackwell GPU, Ubuntu ARM64 / Wayland & X11) with **CUDA hardware-accelerated encoding/decoding**:

- Download `yundesk-linux-arm64-spark-*.deb` (or `.AppImage`) from [GitHub Releases](https://github.com/AiyaFun/yundesk-public/releases)
- Install on DGX Spark:
  ```bash
  sudo apt install ./yundesk-linux-arm64-*.deb
  ```
- Also supports **Windows ARM64** (Snapdragon X / Surface / Mac VM Win11 ARM) alongside **Windows x64**, **macOS Apple Silicon**, **Android**, **iOS**, and **HarmonyOS**.
