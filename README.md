<div align="center">

# 🧹 Adobe Service Purge

**Close unnecessary Adobe background processes with a single file.**

![Version](https://img.shields.io/badge/version-1.0-8A2BE2?style=for-the-badge)
![Platform](https://img.shields.io/badge/platform-Windows%20%7C%20macOS-0078D6?style=for-the-badge)
![Language](https://img.shields.io/badge/language-Batch%20%7C%20Bash-4EAA25?style=for-the-badge)
![Install](https://img.shields.io/badge/install-not%20required-orange?style=for-the-badge)

[Features](#-features) • [Quick Start](#-quick-start) • [macOS](#-macos) • [Automation](#-automation) • [Processes](#-processes) • [Disclaimer](#%EF%B8%8F-disclaimer)

</div>

---

## ✨ Features

| | Feature | Description |
|---|---|---|
| ⚡ | **One-click purge** | Stops Adobe background processes from a simple menu |
| 📺 | **Live results** | Shows each process as closed, not running or failed |
| 🤖 | **Automation** | Cleans up when you open an Adobe app |
| 🔒 | **Safe mode** | Automation keeps licensing and extension panel processes running |
| 📦 | **Portable** | Single file, no installation |

## 🚀 Quick Start

### 🪟 Windows

1. Download `Adobe_Service_Purge.bat`.
2. Save your work and close your Adobe apps.
3. Run the file and choose **Purge now**.

> 💡 If something fails to close, run the file as administrator.

```text
---------------- Adobe Service Purge ----------------

  Automation: OFF

  [1] Purge now
  [2] Enable automation
  [3] About
  [4] Exit
```

## 🍎 macOS

1. Download `Adobe_Service_Purge.command`.
2. Save your work and close your Adobe apps.
3. Open Terminal and run:

```bash
bash ~/Downloads/Adobe_Service_Purge.command
```

The menu is the same as on Windows. Automation uses a LaunchAgent (`com.r1uw.adobeservicepurge`) and needs no `sudo`. It closes the same kinds of helper processes and leaves licensing and extension panel processes running. macOS may restart some of them. **Disable automation** removes everything it installed.

## 🤖 Automation

The details below describe Windows; on macOS the flow is the same.

Choose **Enable automation** in the menu. No administrator rights needed.

```mermaid
flowchart LR
    A[Windows starts] --> B[Watcher runs in background]
    B --> C{Adobe app opened?}
    C -- No --> B
    C -- Yes --> D[Wait about 30 s]
    D --> E[Close extra processes]
    E --> B
```

**Watched apps:** Photoshop, After Effects, Premiere, Illustrator, InDesign, Media Encoder, Lightroom, Audition, Animate, Acrobat.

The script copies itself to `%LOCALAPPDATA%\AdobeServicePurge` and starts with Windows through your user's `Run` registry key.

- **Update:** run the new file, choose **Disable automation**, then **Enable automation**.
- **Remove:** choose **Disable automation**, then delete the folder above.

## 📋 Processes

Windows process names are listed below.

| Process | Purge now | Automation |
|---|:---:|:---:|
| `Creative Cloud.exe` | ✅ | ✅ |
| `Creative Cloud Helper.exe` | ✅ | ✅ |
| `Adobe CEF Helper.exe` | ✅ | ✅ |
| `CCXProcess.exe` | ✅ | ✅ |
| `CCLibrary.exe` | ✅ | ✅ |
| `CoreSync.exe` | ✅ | ✅ |
| `AdobeNotificationClient.exe` | ✅ | ✅ |
| `acrotray.exe` | ✅ | ✅ |
| `Adobe Desktop Service.exe` | ✅ | ❌ |
| `AdobeIPCBroker.exe` | ✅ | ❌ |
| `CEPHtmlEngine.exe` | ✅ | ❌ |
| `AdobeUpdateService.exe` | ✅ | ❌ |

> ⚠️ While these are closed, cloud sync, CC Libraries and notifications may not work. Adobe may restart some of them.

## ⚠️ Disclaimer

This tool does **not** uninstall or crack any Adobe product. It only stops background processes. Use it at your own risk. Not affiliated with Adobe.

---

<div align="center">

Made by [**r1uw**](https://github.com/r1uw) · Discord: `r1uw`

⭐ If you find it useful, give the project a star!

</div>
