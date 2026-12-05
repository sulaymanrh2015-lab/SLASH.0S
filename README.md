# SLASH.0S
SLASH.OS is a custom, mobile-first Linux desktop environment built for Android devices (including non-Snapdragon / MediaTek / Unisoc phones). Powered by Termux, Debian, and Termux:X11, it delivers a responsive touch-optimized UI, custom animated boot sequence, multi-user PIN lock screen, and Windows .exe compatibility right on your phone—without requiring root.

Features

• Custom Animated Boot Screen: Full-screen spinning / terminal animation with a real-time [####....] progress bar.
• Multi-User Lock Screen: Touch keypad login supporting multiple accounts (TEST & MYOS) with a built-in FORGOT / CHANGE PIN recovery system.
• Mobile-First Taskbar UI: Custom bottom dock featuring the / Start Menu, a one-tap KB on-screen keyboard toggle, a SWITCH window cycler, and a live clock.
• Windows .exe Support: Pre-configured with Wine/Box64 so you can run lightweight Windows apps and indie PC mods directly from your phone's Downloads folder.
• Seamless Android Integration: Links directly to /sdcard/Download and lets you switch back to your stock Android OS anytime.

Requirements

Before installing, make sure you have these two apps installed on your Android device (download from F-Droid or GitHub Releases, not the Google Play Store):
1. Termux
2. Termux:X11
(Recommended: Android 10+ with at least 4 GB of free storage.)

Quick Installation

1. Open Termux and grant storage permission:bash
termux-setup-storage
Use code with caution.
2. Run the automated SLASH.OS installer:bash
curl -sL https://raw.githubusercontent.com/sulaymanrh2015-lab/SLASH.0S/refs/heads/main/install.sh | bash
Use code with caution.
4. Once finished, boot into SLASH.OS anytime by typing:bash
slash
Use code with caution.

Default Login Credentials

• Accounts: TEST or MYOS
• Default PIN: 2015
• Master Recovery Code: 0000 (Tap FORGOT / CHANGE PIN on the lock screen to set a new PIN)

Tips for the Best Mobile Experience

• Touch Controls: Open Termux:X11 Preferences (swipe from the left edge or press Back) and set Touchscreen input mode to Direct touch.
• Prevent Background Disconnects: In Android Settings > Apps, set battery usage for both Termux and Termux:X11 to Unrestricted. On Android 12+, enable Disable child process restrictions in Developer options.

