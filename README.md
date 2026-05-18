<div align="center">

# 󰂚 Quickshell Notification Center

### A sleek, glassmorphic notification hub for your Wayland desktop.

[![Quickshell](https://img.shields.io/badge/Framework-Quickshell-ff69b4?style=for-the-badge&logo=qt)](https://github.com/outfoxxed/quickshell)
[![Mako](https://img.shields.io/badge/Integration-Mako-blue?style=for-the-badge&logo=linux)](https://github.com/emersion/mako)
[![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)](LICENSE)
[![User](https://img.shields.io/badge/User-Azeem-purple?style=for-the-badge)](https://github.com/Azeem)

---

[Features](#-key-features) • [Installation](#-installation) • [Theming](#-theming) • [Configuration](#-configuration)

</div>

## ✨ Overview

**Quickshell Notification Center** is a high-performance, aesthetically pleasing notification menu built with **Quickshell** and **QML**. It bridges the gap between terminal-centric notification daemons like **Mako** and modern, interactive desktop environments. 

Featuring a stunning glassmorphic design, smooth animations, and real-time D-Bus integration, it provides a centralized hub to view and manage your notifications with style.

---

## 🚀 Key Features

-   **💎 Glassmorphism UI:** Translucent backgrounds with soft borders and subtle gradients for a modern look.
-   **⚡ Real-time Updates:** Instantly listens to D-Bus for new notifications and updates the view without lag.
-   **📜 Persistent History:** Seamlessly pulls history from Mako, ensuring you never miss a message.
-   **🎨 Dynamic Theming:** Automatically synchronizes with the **Omarchy** theme engine, adapting colors in real-time.
-   **🎭 Fluid Animations:** Powered by QtQuick's animation engine for bouncy scales and smooth fades.
-   **🧹 Bulk Actions:** One-click "Dismiss All" to keep your workspace clean.
-   **📱 Responsive Design:** Centered layout with built-in scrolling for long notification histories.

---

## 🛠 Installation

### Prerequisites

Ensure you have the following installed:
-   [Quickshell](https://github.com/outfoxxed/quickshell)
-   [Mako](https://github.com/emersion/mako) (for history integration)
-   [Nerd Fonts](https://www.nerdfonts.com/) (specifically `Symbols Nerd Font` for icons)
-   `python3` and `tomllib` (for theme synchronization)

### Setup

1.  **Clone the repository:**
    ```bash
    mkdir -p ~/.config/quickshell/notifications
    cd ~/.config/quickshell/notifications
    # Copy the files here
    ```

2.  **Run with Quickshell:**
    ```bash
    quickshell
    ```

---

## 🎨 Theming

The Notification Center reads its color palette from `~/.config/omarchy/current/theme/colors.toml`. It watches this file for changes, allowing for instantaneous theme switching without restarts.

| Property | Default Value | Description |
| :--- | :--- | :--- |
| **Accent** | `#cba6f7` | Used for icons, buttons, and highlights. |
| **Background** | `#11111b` | The base color for the glass card. |
| **Foreground** | `#cdd6f4` | Primary text color. |
| **Surface** | `#1e1e2e` | Individual notification item background. |

---

## 🧩 Architecture

```mermaid
graph TD
    DBus[D-Bus Notifications] -->|Monitor| Watcher[notificationWatcher]
    Mako[Makoctl History] -->|Fetch| History[makoHistory]
    Omarchy[Omarchy Theme] -->|Watch| Theme[themeLoader]
    Watcher -->|Trigger| UI[QML ShellRoot]
    History -->|Populate| UI
    Theme -->|Style| UI
    UI -->|IPC| Toggle[Toggle Visibility]
```

---

<!-- ## 📜 License

This project is licensed under the **MIT License**. Feel free to use, modify, and distribute it as you see fit. -->

---

<!-- <div align="center">

**Made with ❤️ by [Azeem](https://github.com/Azeem)**

*Transforming notifications into an art form.*

</div> -->
