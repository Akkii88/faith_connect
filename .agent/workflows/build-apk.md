---
description: Build the FaithConnect APK for Android testing
---

To export your application for testing on a physical Android device, follow these steps:

### 1. Build the Release APK
Run the following command in your terminal to generate a production-ready APK:
// turbo
```bash
flutter build apk --release
```

### 2. Locate the File
Once the build is finished, you can find the APK file here:
`build/app/outputs/flutter-apk/app-release.apk`

### 3. Install on Smartphone
1. Transfer the `.apk` file to your smartphone (via USB, Google Drive, or Slack).
2. On your phone, open the file.
3. If prompted, enable "Install from unknown sources" in your Android settings.

### Optional: Build for Play Store
If you are ready for a Google Play Store submission, use:
```bash
flutter build appbundle
```
