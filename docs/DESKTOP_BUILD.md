# Desktop Build Guide

Build and run Scrudu as a native desktop app on Linux, Windows, or macOS.
All three platforms share the same Flutter codebase — no code changes required.

---

## Linux

### Prerequisites

Install the required build tools:

```bash
sudo apt install clang cmake ninja-build g++ pkg-config libgtk-3-dev
```

Verify Flutter desktop support is enabled:

```bash
flutter config --enable-linux-desktop
flutter doctor
```

### Build

**Debug (for development):**

```bash
flutter run -d linux
```

**Release (optimised, for distribution):**

```bash
flutter build linux --release
```

### Output

The release binary is located at:

```
build/linux/x64/release/bundle/scrudu
```

Run it directly:

```bash
./build/linux/x64/release/bundle/scrudu
```

### Packaging for Distribution

**Debian package (.deb):**

```bash
flutter pub add --dev flutter_distributor
flutter_distributor package --platform linux --targets deb
```

**Snap package (.snap):**

```bash
flutter_distributor package --platform linux --targets snap
```

**AppImage:**

```bash
flutter_distributor package --platform linux --targets appimage
```

---

## Windows

### Prerequisites

1. **Visual Studio 2022** — download from https://visualstudio.microsoft.com/
   - During installation, select the **"Desktop development with C++"** workload
   - Ensure these components are checked:
     - MSVC v143 build tools
     - Windows 10/11 SDK
     - C++ CMake tools for Windows

2. **Flutter SDK** — install from https://docs.flutter.dev/get-started/install/windows
   - Add Flutter to your system PATH
   - Run `flutter doctor` to verify setup

3. Enable Windows desktop support:

```bash
flutter config --enable-windows-desktop
flutter doctor
```

### Build

**Debug (for development):**

```bash
flutter run -d windows
```

**Release (optimised, for distribution):**

```bash
flutter build windows --release
```

### Output

The release executable is located at:

```
build\windows\x64\runner\Release\scrudu.exe
```

Run it directly — the `.exe` and its companion DLLs in the same folder are all that's needed.

### Packaging for Distribution

**MSIX installer (recommended for Windows):**

Add the `msix` package:

```bash
flutter pub add --dev msix
```

Add MSIX config to `pubspec.yaml`:

```yaml
msix_config:
  display_name: Scrudu
  publisher_display_name: Scrudu
  identity_name: com.scrudu.app
  msix_version: 1.0.2.0
  logo_path: assets/icon/app_icon.png
```

Build the installer:

```bash
flutter pub run msix:create
```

---

## macOS

### Prerequisites

1. **Xcode** — install from the Mac App Store
   - After installing, accept the license:
     ```bash
     sudo xcodebuild -license accept
     ```
   - Install command line tools:
     ```bash
     xcode-select --install
     ```

2. **CocoaPods** — required for macOS Flutter builds:

```bash
sudo gem install cocoapods
```

3. **Flutter SDK** — install from https://docs.flutter.dev/get-started/install/macos
   - Add Flutter to your PATH
   - Run `flutter doctor` to verify setup

4. Enable macOS desktop support:

```bash
flutter config --enable-macos-desktop
flutter doctor
```

### Build

**Debug (for development):**

```bash
flutter run -d macos
```

**Release (optimised, for distribution):**

```bash
flutter build macos --release
```

### Output

The release app bundle is located at:

```
build/macos/Build/Products/Release/scrudu.app
```

To install, drag `scrudu.app` into your Applications folder.

### Packaging for Distribution

**DMG installer:**

```bash
flutter pub add --dev dmg
flutter pub run dmg:create
```

**Direct distribution:**

Zip the `.app` bundle and share it. Recipients can unzip and drag to Applications.

> Note: For App Store distribution, you'll need an Apple Developer account and code signing certificates.

---

## Common Notes

### Flutter Doctor

Before building for any platform, always run:

```bash
flutter doctor
```

This checks that all required tools are installed. Fix any issues it reports before building.

### Environment File

The app requires a `.env` file in the project root with Supabase credentials. This file is included as a Flutter asset — ensure it exists before building:

```
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key
```

### App Version

The current version is defined in `pubspec.yaml`:

```yaml
version: 1.0.2+2
```

Format: `major.minor.patch+buildNumber`. Update this before each release build.

### Responsive Layout

The current UI is designed for mobile. On desktop/tablet screens the app will render at mobile proportions inside the larger window. A responsive layout update (side navigation, wider grids) is planned for a future release.
