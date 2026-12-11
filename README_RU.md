<div align="center">
  <img src="docs/images/yundesk-logo.png" width="120" height="120" alt="YunDesk Logo" />
  <h1>YunDesk</h1>
  <p><strong>Лёгкий, быстрый, полностью автономный кроссплатформенный удалённый рабочий стол</strong></p>
  <p>Создан на базе выдающегося открытого проекта <a href="https://github.com/kunkundi/crossdesk">CrossDesk</a> (GPL-3.0)</p>
  <p><a href="README.md">English</a> · <a href="README_ZH.md">简体中文</a> · <a href="README_JA.md">日本語</a> · <a href="README_RU.md">Русский</a></p>
  <p>
    <img src="https://img.shields.io/badge/platform-macOS%20%7C%20Windows%20%7C%20Android%20%7C%20iOS-2563EB?style=flat-square" alt="Platforms" />
    <img src="https://img.shields.io/badge/license-GPL--3.0--only-10B981?style=flat-square" alt="License: GPL-3.0-only" />
    <img src="https://img.shields.io/badge/upstream-kunkundi%2Fcrossdesk-F59E0B?style=flat-square" alt="Upstream: CrossDesk" />
  </p>
</div>

---

## 🙏 Огромная благодарность автору CrossDesk (`@kunkundi`)

> **YunDesk основан на открытом проекте [kunkundi/crossdesk](https://github.com/kunkundi/crossdesk), созданном DI JUNKUN ([@kunkundi](https://github.com/kunkundi)).**

Выражаем искреннее восхищение и огромную благодарность [@kunkundi](https://github.com/kunkundi) за создание этого потрясающего проекта:
- **Собственный движок `MiniRTC`**: минимальная задержка и аппаратное ускорение на macOS, Windows, Android и iOS на уровне коммерческих решений.
- **Чистая кроссплатформенная архитектура**: C++ / Slint + нативные мобильные клиенты, которые приятно развивать.
- **Открытость (GPL-3.0)**: возможность развернуть полностью приватный удалённый рабочий стол на собственном сервере.

👉 **Если вам нравится YunDesk, обязательно поставьте звезду оригинальному проекту ⭐⭐⭐:**
**[https://github.com/kunkundi/crossdesk](https://github.com/kunkundi/crossdesk)**

---

## 📸 Скриншоты

<p align="center">
  <img src="docs/images/desktop-main-en.png" width="760" alt="YunDesk Desktop Showcase" />
</p>
<p align="center">
  <img src="docs/images/yundesk-android-home.png" width="250" alt="YunDesk Android home in an offline demo" />
</p>

---

## ✨ Основные улучшения YunDesk (2026-12)

- **🖥️ Режим двух экранов 50/50 в одном окне**: оба монитора рядом с прямым управлением мышью и сниженной нагрузкой на CPU/RAM.
- **🎙️ Голосовой ввод и диктовка на macOS**: мгновенный вызов по клавише `Option` без лишних кликов.
- **⚡ Быстрое переключение экранов на мобильных**: кэширование `SCShareableContent` на macOS, мгновенный запрос IDR-кадра на Android, отсутствие чёрного экрана на iOS.
- **📱 Удобная мобильная панель**: сворачиваемая нижняя панель действий, авто-открытие клавиатуры при нажатии на текстовое поле, синхронный поворот всего интерфейса.
- **🔄 Автономные OTA-обновления (Ed25519)** и быстрое обновление статуса устройств (10s / 25s).

---

## 🚀 Самостоятельное развёртывание

```bash
git clone --recursive https://github.com/AiyaFun/yundesk-public.git
cd yundesk-public
# Замените your-server.example.com на IP или домен вашего сервера
grep -rl "your-server.example.com" apps/ | xargs sed -i 's/your-server.example.com/YOUR_SERVER_IP/g'
```
Для серверной части используйте [kunkundi/crossdesk-server](https://github.com/kunkundi/crossdesk-server).

---

## 📜 Лицензия

Распространяется под лицензией **[GPL-3.0-only](LICENSE)**, как и оригинальный [CrossDesk](https://github.com/kunkundi/crossdesk). Все оригинальные уведомления об авторских правах **DI JUNKUN (`kunkundi`)** сохранены.
