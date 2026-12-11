<div align="center">
  <img src="docs/images/yundesk-logo.png" width="120" height="120" alt="YunDesk Logo" />
  <h1>YunDesk</h1>
  <p><strong>軽量・超高速・完全セルフホスト対応のクロスプラットフォーム リモートデスクトップ</strong></p>
  <p>素晴らしいオープンソースプロジェクト <a href="https://github.com/kunkundi/crossdesk">CrossDesk</a>（GPL-3.0）をベースに拡張</p>
  <p><a href="README.md">English</a> · <a href="README_ZH.md">简体中文</a> · <a href="README_JA.md">日本語</a> · <a href="README_RU.md">Русский</a></p>
  <p>
    <img src="https://img.shields.io/badge/platform-macOS%20%7C%20Windows%20%7C%20Android%20%7C%20iOS-2563EB?style=flat-square" alt="Platforms" />
    <img src="https://img.shields.io/badge/license-GPL--3.0--only-10B981?style=flat-square" alt="License: GPL-3.0-only" />
    <img src="https://img.shields.io/badge/upstream-kunkundi%2Fcrossdesk-F59E0B?style=flat-square" alt="Upstream: CrossDesk" />
  </p>
</div>

---

## 🙏 原作者 CrossDesk（`@kunkundi`）への深い感謝と敬意

> **YunDesk は、DI JUNKUN（[@kunkundi](https://github.com/kunkundi)）氏による傑作オープンソースプロジェクト [kunkundi/crossdesk](https://github.com/kunkundi/crossdesk) をベースに開発されています。**

[@kunkundi](https://github.com/kunkundi) 氏の圧倒的な技術力とオープンソースへの貢献に心から敬意を表します：
- **独自開発の `MiniRTC` エンジン**：macOS / Windows / Android / iOS すべてでハードウェア支援による超低遅延・高画質を実現。
- **洗練された C++ / Slint / モバイル設計**：保守性と拡張性に優れた非常に美しいアーキテクチャ。
- **寛大な GPL-3.0 公開**：誰でも自分のサーバーで安全・高速なリモートデスクトップを構築できる自由を提供してくれました。

👉 **YunDesk を気に入っていただけたら、ぜひまず本家 CrossDesk に Star ⭐⭐⭐ をお願いします：**
**[https://github.com/kunkundi/crossdesk](https://github.com/kunkundi/crossdesk)**

---

## 📸 スクリーンショット

<p align="center">
  <img src="docs/images/desktop-main-en.png" width="760" alt="YunDesk Desktop Showcase" />
</p>
<p align="center">
  <img src="docs/images/yundesk-android-home.png" width="250" alt="YunDesk Android home in an offline demo" />
</p>

---

## ✨ YunDesk の主な拡張機能（2026-12）

- **🖥️ 同一ウィンドウ内 50/50 デュアル画面並排表示**：別ウィンドウを開かずに左右 50% ずつ同時操作（右画面ホバー追従・事前縮小による低 CPU/メモリ負荷）。
- **🎙️ macOS 音声入力・ディクテーション連携**：リモート画面内で `Option` キーを押すだけで音声入力を起動。
- **⚡ モバイル画面切替の高速化**：macOS 側 `SCShareableContent` キャッシュ、Android 即時 IDR キーフレーム要求、iOS 黒画面フラッシュ解消。
- **📱 モバイル操作性の大幅改善**：折りたたみ式ボトムクイックドック、リモート入力欄タップ時の自動 IME 表示、画面とドックの連動回転。
- **🔄 セルフホスト OTA（Ed25519 署名）＆ 高速プレゼンス更新**。

---

## 🚀 セルフホスト手順

```bash
git clone --recursive https://github.com/AiyaFun/yundesk-public.git
cd yundesk-public
# your-server.example.com をご自身のサーバー IP/ドメインに置換してください
grep -rl "your-server.example.com" apps/ | xargs sed -i '' 's/your-server.example.com/YOUR_SERVER_IP/g'
```
サーバー構築は [kunkundi/crossdesk-server](https://github.com/kunkundi/crossdesk-server) をご参照ください。

---

## 📜 ライセンス

本プロジェクトは本家 CrossDesk と同じく **[GPL-3.0-only](LICENSE)** で公開されています。原作者 **DI JUNKUN (`kunkundi`)** および貢献者の著作権表示をすべて保持しています。
