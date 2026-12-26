# Screen Crack Simulator (IOS)

A realistic LCD ink damage simulation for iPhone.

ScreenCrack recreates the appearance of a damaged phone screen with a spreading black ink effect.

## Features

- **Custom Home Screen:** Displays a supplied iPhone home screen image as the app background.
- **Motion Detection:** Uses CoreMotion to detect movement patterns associated with a drop.
- **Ink Damage Effect:** A black ink shape appears near the bottom-left corner and gradually spreads.
- **Touch Interaction:** Press and hold the ink area to continue spreading it. Release to pause.
- **iOS Status Bar:** Keeps the native status bar visible and allows iOS Dynamic Island activities to remain system-controlled.

## How It Works

1. Open ScreenCrack.
2. The app monitors device motion.
3. When a drop-like movement and impact are detected, the ink effect is triggered.
4. Press and hold the ink area to expand the effect further.

## Important Notes

- This is a visual simulation, not actual screen damage.
- The effect is displayed only inside the ScreenCrack app.
- It does not overlay the iOS Home Screen or other applications.
- Drop detection depends on device motion and may not identify every drop.

## Requirements

- iPhone
- iOS version supported by the project
- Motion sensor access

## Project

**Name:** Screen Crack Simulator
**Platform:** iOS  
**Framework:** SwiftUI  
**Motion Detection:** CoreMotion

---

Made for fun and visual simulation.
