# DropScreenSim

SwiftUI iOS demo: simulated iPhone home screen with a visual screen-damage overlay.

## Build an unsigned IPA using GitHub Actions (no Mac required)

1. Extract this ZIP.
2. Create a new GitHub repository.
3. Upload **all contents** of this folder to the repository. Keep `.github/workflows/build-ipa.yml` at exactly that path.
4. Open the repository's **Actions** tab.
5. Choose **Build unsigned IPA** → **Run workflow**.
6. When the run finishes, open it and download the `DropScreenSim-unsigned-IPA` artifact.
7. Extract that artifact ZIP to get `DropScreenSim-unsigned.ipa`.
8. Import the IPA into ESign and sign it with a certificate/profile you are authorized to use. The GitHub output is unsigned and cannot be installed as-is.

## Limitations

- The simulated damage is drawn only inside this app, not over SpringBoard or other apps.
- iOS does not guarantee continuous background execution for ordinary apps, so fall detection is best-effort and works most reliably while the app is active.
- Motion detection can have false positives or miss events. Use **Try effect** to preview the overlay.
- This is a visual simulation; it does not detect actual display damage.
