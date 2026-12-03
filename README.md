# Shorekeeper — KDE Plasma 6 Transparent Glass UI

> *Black Shores Calibration: Nominal.*  
> A clear Midnight Navy frosted-glass KDE Plasma 6 setup inspired by **Shorekeeper** (*Wuthering Waves*), tailored for **EndeavourOS** on a **1440×900 (16:10)** display (**MacBookAir7,2**).

![Shorekeeper KDE Plasma 6 Desktop](screenshots/desktop.png)

---

## Introduction

This setup replaces Plasma's milky default overlays with **28% Midnight Navy (`#080F20`) glass**, crisp **1px Ice Blue (`#B9E5FA`) borders**, and **Spectral Cyan (`#75D8F5`)** accents across panels, widgets, notifications, window chrome, terminal, GTK/Qt apps, and Firefox.

### Target Stack
- **Distro / Kernel:** EndeavourOS Linux (`x86_64`, `linux-zen`)
- **Hardware:** MacBookAir7,2 — `1440×900` (`16:10`, Scale `1`)
- **Desktop:** KDE Plasma `6.8.3` (Wayland / KWin)
- **Terminal:** Ghostty (`1.4.0`, `ext-background-effect-v1` frosted blur)
- **Icons / GTK:** `Papirus-Dark` / `adw-gtk3-dark`
- **Browser:** Firefox (`userChrome.css` + `userContent.css`)

---

## Color Palette

| Role | Hex | Usage |
| :--- | :--- | :--- |
| **Midnight Navy** | `#080F20` | Primary glass surface (`0.28` panels/cards, `0.58` Ghostty) |
| **Deep Slate** | `#101D36` | Secondary containers, active tabs, hover states |
| **Spectral Cyan** | `#75D8F5` | Active day indicator, focus rings, dock dots, notification dot |
| **Ice Blue** | `#B9E5FA` | 1px glass borders, dividers, media controls |
| **Moonlight White** | `#F2F7FF` | Primary typography with subtle `Text.Raised` shadow |
| **Mist Slate** | `#B7C9DB` | Secondary text, inactive window labels |
| **Soft Lavender** | `#B9B9EF` | DND state and terminal accents |

---

## What's Included

- **Plasma Desktop Theme (`local/share/plasma/desktoptheme/Shorekeeper-Glass/`):**
  - Seamless 9-slice SVGs (`panel-background.svg`, `dialogs/background.svg`, `tooltip.svg`) with `fill-opacity="0.28"`, 1px `#B9E5FA` border (`0.32`), `16px` rounded corners, and matched blur masks.
  - `widgets/tasks.svg` with glowing `#75D8F5` active dock indicators.
- **Custom QML Plasmoids (`local/share/plasma/plasmoids/`):**
  - `com.shorekeeper.calendar`: `216×216` glass card (`radius: 22`) with dynamic 5/6-row grid centering, uppercase month title, and glowing `#75D8F5` current-day badge.
  - `com.shorekeeper.clock`: `216×216` glass card (`radius: 22`) with a 60-tick rounded-rectangle perimeter ring and clean bold `HH:mm` readout.
  - `com.shorekeeper.mediacapsule`: Flattened top-center capsule (`[Bell + #75D8F5 dot] | HH:mm | ♪ Track |< ▶ >|`) plus `NotificationOverlay.qml` (`LayerShell.Window` `275px` compact glass notification pills aligned `8px` below the top-right tray).
- **Window Chrome & KWin (`local/share/aurorae/themes/Shorekeeper-Glass/`, `config/kwinrc`, `config/kwinrulesrc`):**
  - Custom `Shorekeeper-Glass` Aurorae theme with centered `12×12` macOS-style Red/Yellow/Green window controls on the top-left (`ButtonsOnLeft=XIA`).
  - Blur enabled (`BlurStrength=4`, `NoiseStrength=0`) with `contrastEnabled=false` to eliminate grey wash.
  - Consistent KWin opacity & decoration rules across KDE/Qt and CSD apps.
- **Applications (`config/`):**
  - **Ghostty:** `#080F20` at `0.58` opacity + `background-blur = true`, balanced `16×14` padding, JetBrains Mono.
  - **Firefox:** `user.js`, `userChrome.css`, and `userContent.css` bringing Midnight Navy glass, top-left macOS buttons, pill tabs, and blurred `about:newtab` styling.
  - **GTK3 / GTK4 & KDE/Qt:** Synchronized `Shorekeeper.colors`, `breezerc` (`MenuOpacity=78`), `gtk-decoration-layout=close,minimize,maximize:`, and matching macOS titlebutton CSS.
- **Wallpaper (`wallpaper/shorekeeper_mirrored.png`):**
  - Horizontally flipped Shorekeeper wallpaper placing her on the far-left to keep the right widget stack unobstructed.

---

## Installation

> **Important (KDE Plasma 6):** Always stop `plasmashell` before editing Plasma configs and wipe `~/.cache/plasma* ~/.cache/ksvg*` before starting it again.

```bash
git clone https://github.com/afrizal1211/shorekeeper-kde-plasma6.git
cd shorekeeper-kde-plasma6
chmod +x install.sh
./install.sh
```

For **Firefox**, copy `config/firefox/user.js` and `config/firefox/chrome/` into your active profile (`~/.mozilla/firefox/<profile>/`), symlink `~/.config/shorekeeper_mirrored.png` to `chrome/shorekeeper_bg.png`, and restart Firefox.
