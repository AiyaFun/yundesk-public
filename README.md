<div align="center">
  <img src="docs/images/yundesk-logo.png" width="120" height="120" alt="YunDesk Logo" />
  <h1>YunDesk</h1>
  <p><strong>Lightweight, ultra-fast, 100% self-hostable cross-platform remote desktop</strong></p>
  <p>Built on the extraordinary open-source project <a href="https://github.com/kunkundi/crossdesk">CrossDesk</a> (GPL-3.0)</p>
  <p><a href="README.md">English</a> · <a href="README_ZH.md">简体中文</a> · <a href="README_JA.md">日本語</a> · <a href="README_RU.md">Русский</a></p>
  <p>
    <a href="https://github.com/AiyaFun/yundesk-public/releases/latest"><img src="https://img.shields.io/badge/Download-v2.0.7%20Releases-2563EB?style=flat-square" alt="Download" /></a>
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

## 🤖 AI One-Click Self-Hosted Server Deployment

> **Important**: YunDesk **does NOT include any public or shared cloud server**. You must deploy your own signaling + TURN relay server on your own VPS (a basic 1C1G/2C2G Linux server works great), then enter your server IP and port `9099` in **YunDesk → Settings → Server**.

Copy the prompt below into **Claude Code / Cursor / Antigravity / Codex** to deploy your own server in ~3 minutes:

````markdown
Help me deploy my own private YunDesk (CrossDesk-compatible) signaling + TURN server on my Linux VPS:
- Server SSH: root@<YOUR_VPS_IP>
- Public IP: <YOUR_VPS_IP>

Requirements:
1. Install and configure `crossdesk-server` (from https://github.com/kunkundi/crossdesk-server) and `coturn` as native `systemd` services (no Docker required).
2. Generate a strong random `COTURN_AUTH_SECRET` and self-signed TLS certificates for signaling.
3. Configure ports:
   - Signaling: `9099/TCP`
   - STUN/TURN: `3478/TCP+UDP`
   - TURN relay range: `50000-60000/UDP`
4. Enable both services on boot, verify `systemctl status` and listening ports (`ss -tulpn`), and remind me which ports to open in my cloud firewall.
5. At the end, print the exact Server IP and Port (`9099`) for me to enter in YunDesk Settings.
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
