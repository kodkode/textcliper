# TextClipper

A macOS menu bar app that copies text from anything on your screen. Press the shortcut, drag over an area, and the text in it lands on your clipboard.

Website: [textclipper.app](https://textclipper.app)

## What it does

- **Capture text:** press ⌘⇧8 (you can change it) or choose **Capture Screenshot** from the menu bar icon, then select an area of the screen.
- **On-device OCR:** Apple's Vision framework reads the text on your Mac by default. On macOS 26 and later it also keeps paragraphs, lists and tables; tables are copied as Markdown.
- **AI-Enhanced OCR (optional):** use OpenAI, Google Gemini or OCR.space with your own API key. If the service fails, TextClipper falls back to on-device OCR.
- **Scan QR/Barcode:** select a code on screen to copy its contents.
- **Additive Clipboard:** add each capture to the end of the clipboard instead of replacing it. Turning this off clears the clipboard.
- **History:** search, copy and delete past captures. By default it keeps up to 500 captures for 30 days; both limits are in Settings.
- **iCloud sync (optional):** share history between your Macs. Turn it on at the bottom of the History window.

On macOS 14 and 15, on-device OCR is set up for English, French, Italian, German, Spanish, Brazilian Portuguese, Russian and Ukrainian. For other languages there, use AI-Enhanced OCR.

## Requirements

- macOS 14 or later
- To build it: Xcode with the macOS 26 SDK (Xcode 26 or later)

## Permissions

| Permission | When it is needed |
|---|---|
| Screen Recording | Always, to capture the area you select |
| Accessibility | Only if you set a shortcut made of several key presses in a row |
| Notifications | Optional, for messages such as a barcode result or a failed AI request |

If you hide the menu bar icon, open TextClipper again from Applications to get back to Settings.

## Privacy

- With AI-Enhanced OCR off, captures are read on your Mac. With it on, the selected image is sent to the provider you chose.
- The temporary screenshot is deleted after it has been read.
- History is stored encrypted (AES-GCM), with the key in your macOS Keychain. API keys are also kept in the Keychain.
- With iCloud sync on, captured text goes to your private iCloud database in an encrypted field. The time, character and word counts, and Mac name are stored alongside it as ordinary fields.

## Build and run

1. Open `textclipper.xcodeproj` in Xcode. Xcode downloads [Sparkle](https://github.com/sparkle-project/Sparkle), the only package the app depends on.
2. Select the `textclipper` scheme. The shared scheme in the repository, `textcliper`, still uses the project's old name. If `textclipper` is missing, use **Product → Scheme → Manage Schemes → Autocreate Schemes Now**.
3. Under **Signing & Capabilities**, choose your team. If you are not on the original team, you also need your own bundle identifier and iCloud container. The container ID is set in both `textclipper/textclipper.entitlements` and `textclipper/CloudSyncService.swift`.
4. Press ⌘R. The app has no Dock icon; look for it in the menu bar.

From the terminal:

```bash
# Build
xcodebuild build -project textclipper.xcodeproj -scheme textclipper -configuration Debug

# Run the tests
xcodebuild test -project textclipper.xcodeproj -scheme textclipper -destination 'platform=macOS'
```

### Helper scripts

| Script | What it does |
|---|---|
| `install_to_applications.sh` | Builds the Release version, replaces the copy in `/Applications` and opens it |
| `reset_onboarding.sh` | Shows the welcome screens again on the next launch |
| `reset_for_fresh_install.sh` | Removes the app and its data, including history and API keys. It also resets Screen Recording permission for **every** app on the Mac |
| `create_final_dmg.sh` | Archives, exports and packages the app as a DMG |

## Project layout

| Path | Contents |
|---|---|
| `textclipper/AppDelegate.swift` | Startup, the menu, and the capture flow |
| `textclipper/OCRService.swift` | Screen capture, on-device OCR and barcode scanning |
| `textclipper/DocumentTextFormatter.swift` | Text and table formatting on macOS 26 and later |
| `textclipper/OpenAIService.swift`, `GeminiService.swift`, `OCRSpaceService.swift` | AI-Enhanced OCR providers |
| `textclipper/AIModelCatalog.swift` | The AI models offered in the menu and Settings |
| `textclipper/HistoryService.swift`, `EncryptionService.swift`, `CloudSyncService.swift` | History, its encryption, and iCloud sync |
| `textclipper/HotkeyManager.swift` | The global shortcut |
| `textclipper/SparkleService.swift` | App updates |
| `textclipperTests/`, `textclipperUITests/` | Tests |
| `sparkle_tools/` | Sparkle's command-line tools for signing updates |
| `documentation/` | Older notes on the App Store, entitlements and iCloud; some describe earlier versions |

## Releasing an update

Installed copies check `https://textclipper.app/downloads/appcast.xml` for updates, and Sparkle verifies each download's signature.

The full steps are in [`.agent/workflows/release-update.md`](.agent/workflows/release-update.md). Three things differ from what it says:

- **Version numbers** are the `MARKETING_VERSION` and `CURRENT_PROJECT_VERSION` build settings in the Xcode project, not values in `Info.plist`. The build number must go up with every release.
- **The update feed** is `downloads/appcast.xml`. The `appcast.xml` in the root folder is not the one the app reads.
- **`firebase deploy`** needs a Firebase configuration that is not in this repository.

The private key that signs updates must never be committed.
