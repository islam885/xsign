# 🌌 XSign

**XSign** is a modern, high-performance iOS application designed for managing and signing IPA files. Built with a "Liquid Glass" aesthetic, it brings a futuristic, minimalist experience to iOS system utility tools.

![Version](https://img.shields.io/badge/version-1.0.0-blue)
![Platform](https://img.shields.io/badge/platform-iOS-lightgrey)
![Language](https://img.shields.io/badge/language-Swift-orange)
![Framework](https://img.shields.io/badge/framework-SwiftUI-blue)

---

## ✨ Features

- 💎 **Liquid Glass UI**: A stunning interface based on glassmorphism, deep dark themes (`#0A0A0A`), and native system blurs.
- 📁 **Advanced File Management**: Navigate, rename, and organize your IPA files and certificates directly on your device.
- ✍️ **IPA Signing**: Seamlessly pair IPA files with `.p12` or `.cert` certificates to prepare them for installation.
- 🚀 **Native Performance**: Fully rewritten in Swift/SwiftUI for maximum efficiency and fluidity.
- ☁️ **Cloud Build**: Integrated with GitHub Actions for automated builds without needing a local Mac.

## 🎨 Design Philosophy

XSign is designed to feel like a natural extension of iOS, while pushing the boundaries of visual style:
- **Color Palette**: Pure black backgrounds with white accents and translucent glass surfaces.
- **Interactions**: Heavy use of `Haptics` and `SwiftUI` animations for a tactile feel.
- **Typography**: Clean, bold system fonts for maximum readability.

## 🛠 Tech Stack

- **Language**: Swift 5.9+
- **UI Framework**: SwiftUI
- **Project Generation**: XcodeGen (to enable Windows-to-GitHub development)
- **CI/CD**: GitHub Actions (macOS runners)
- **Storage**: iOS FileSystem (Documents directory)

## 🚀 Build & Installation

### For Developers (Build via GitHub)
You don't need a Mac to build the project. XSign uses **XcodeGen** to generate the project on the fly in the cloud.

1. Fork this repository.
2. Go to the **Actions** tab.
3. Select **Build IPA** and click **Run workflow**.
4. Download the resulting `.ipa` artifact from the build logs.

### Manual Build (Xcode)
If you have a Mac:
```bash
brew install xcodegen
xcgen
open XSign.xcodeproj
```

## 📂 Project Structure

```text
XSign/
├── .github/workflows/   # CI/CD Pipelines (Build IPA)
├── src/
│   ├── Theme/          # Glassmorphism, Colors & Modifiers
│   ├── Views/          # SwiftUI Screens (Files, Signing, etc.)
│   ├── Services/       # Business Logic (FileService, SigningService)
│   └── Models/         # Data Structures
├── project.yml         # XcodeGen Project Configuration
└── README.md
```

---

<p align="center">Developed with ❤️ for the iOS Community</p>
