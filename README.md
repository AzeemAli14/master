<div align="center">

# 󰂚 Quickshell Notification Center

### A sleek, glassmorphic notification hub for your Wayland desktop.

[![Quickshell](https://img.shields.io/badge/Framework-Quickshell-ff69b4?style=for-the-badge&logo=qt)](https://github.com/outfoxxed/quickshell)
[![Mako](https://img.shields.io/badge/Integration-Mako-blue?style=for-the-badge&logo=linux)](https://github.com/emersion/mako)
[![User](https://img.shields.io/badge/User-Azeem-purple?style=for-the-badge)](https://github.com/Azeem)

---

[Features](#-key-features) • [Installation](#-installation) • [Theming](#-theming) • [Configuration](#-configuration) • [Bulk Actions](#-bulk-actions) • [Responsive Design](#-responsive-design) • [Architecture](#-architecture) • [Contributing](#-contributing)

</div>

## ✨ Overview

**Quickshell Notification Center** is a high-performance, aesthetically pleasing notification menu built with **Quickshell** and **QML**. It bridges the gap between terminal-centric notification daemons like **Mako** and modern, interactive desktop environments. 

Featuring a stunning glassmorphic design, smooth animations, and real-time D-Bus integration, it provides a centralized hub to view and manage your notifications with style.

---

## 🚀 Key Features

-   **💎 Glassmorphism UI:** Translucent backgrounds with soft borders and subtle gradients for a modern look.
-   **⚡ Real-time Updates:** Instantly listens to D-Bus for new notifications and updates the view without lag.
-   **🕒 Intelligent Timing:** Displays accurate relative time (e.g., "5m ago") for new messages, with automatic updates every 30 seconds.
-   **🖼️ Smart Icon Mapping:** Automatically detects the application (Firefox, Discord, Spotify, Facebook, etc.) and displays a relevant Nerd Font icon.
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

### 🌬️ Enabling Blur

Since Quickshell 0.2.1 relies on compositor-side blur, you should add a layer rule to your compositor configuration.

**For Hyprland:**
Add the following to your `hyprland.conf`:
```bash
layerrule = blur, notifications-menu
layerrule = ignorealpha 0.5, notifications-menu
```

---
## ⚙️ Configuration
The Notification Center can be customized through the `config.toml` file. Here are some of the configurable options:

| Property | Default Value | Description |
| :--- | :--- | :--- |
| **Max Notifications** | `100` | The maximum number of notifications to display at once. |
| **History Size** | `100` | The maximum number of notifications to store in history. |
| **History File** | `~/.config/mako/history` | The path to the Mako history file. |
| **Theme** | `~/.config/omarchy/current/theme` | The path to the theme directory. |

---
## 🧹 Bulk Actions
Clicking the "Dismiss All" button will send a D-Bus command to Mako to clear all notifications, ensuring a clean slate.

```bashbash
dbus-send --session --dest=org.freedesktop.Notifications --type=method_call /org/freedesktop/Notifications org.freedesktop.Notifications.CloseAll
```
---
## 📱 Responsive Design
The Notification Center is designed to be centered on the screen and can show
a long history of notifications. It provides a built-in scrolling feature to
handle many notifications efficiently.
```qml
ScrollView {
    width: 400
    height: 300
    contentWidth: parent.width
    contentHeight: notificationList.height
    ListView {
        id: notificationList
        width: parent.width - 20
        height: parent.height - 20
        anchors.centerIn: parent
        spacing: 10
        clip: true
        model: notifModel
    }
}
```
---
## 🧩 Architecture
The Notification Center consists of three main components:
1. **notificationWatcher**: A Python script that listens to D-Bus for new notifications and updates the QML UI in real-time.
2. **makoHistory**: A Python script that fetches the notification history from Mako and populates the UI on startup.
3. **themeLoader**: A Python script that monitors the Omarchy theme file for changes and updates the
UI colors accordingly.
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
## 🧑‍💻 Contributing
Contributions are welcome! Please fork the repository and submit a pull request with your improvements or bug
fixes. For major changes, please open an issue first to discuss what you would like to change.

---
