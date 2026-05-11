# Document Scanner Plugin

A Flutter plugin that transforms your device's camera into a powerful document scanner. Easily capture, crop, and enhance document images with a clean, user-friendly interface.

## 🖼️ Screenshots

| Document Capture | Edge Detection | Scanned Result |
|------------------|----------------|-----------------|
| <img src="screenshots/doc_scanner_1.png" width="250"> | <img src="screenshots/doc_scanner_2.png" width="250"> | <img src="screenshots/doc_scanner_3.png" width="250"> |
| *1. Capture your document* | *2. Adjust the edges* | *3. Get perfect scans* |

## ✨ Features

- 📄 Document edge detection and perspective correction using **ML Kit (Android)** and **Vision Kit (iOS)**
- 🖼️ High-quality image capture and processing
- 🎯 Simple and intuitive interface
- 📱 Cross-platform support (Android & iOS)
- ⚡ Fast and efficient scanning powered by native ML capabilities
- 🎨 Multiple page scanning support
- 🔄 Real-time edge detection
- 🌓 Auto-capture mode

## 📦 Installation

Add the following to your `pubspec.yaml` file:

```yaml
dependencies:
  doc_scanner: ^0.0.1
```

Then run:
```bash
flutter pub get
```

## 📝 Usage

### Basic Usage

```dart
import 'package:doc_scanner/doc_scanner.dart';

// Scan a document
final List<String> imagePaths = await DocScanner.scanDocument();

if (imagePaths.isNotEmpty) {
  // Process the scanned images
  for (final path in imagePaths) {
    print('Scanned image: $path');
    // You can now use the image path to display or process the scanned document
  }
}
```

### Error Handling

```dart
try {
  final imagePaths = await DocScanner.scanDocument();
  // Handle successful scan
} on PlatformException catch (e) {
  print('Error: ${e.message}');
  // Handle specific error cases
  if (e.code == 'PERMISSION_DENIED') {
    print('Camera permission was denied');
  }
}
```

## 🏗️ Customization (Optional)

You can customize the scanner's appearance and behavior by passing parameters to `scanDocument()`:

```dart
final imagePaths = await DocScanner.scanDocument(
  // Customize the scanner UI text
  title: 'Scan Document',
  subtitle: 'Position the document within the frame',
  // Enable/disable features
  enableAutoCapture: true,
  enableFlash: true,
  // Customize colors
  primaryColor: Colors.blue,
  secondaryColor: Colors.white,
);
```

## 📱 Platform Setup

### Android

#### Technical Details
This plugin uses **Google's ML Kit** for document scanning on Android, which provides:
- Fast and accurate document detection
- Edge detection and perspective correction
- High-quality image processing
- On-device processing for privacy

#### Permissions
Add the following permissions to your `AndroidManifest.xml` (if not already present):

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-feature android:name="android.hardware.camera" />
```

### iOS

#### Technical Details
This plugin uses **Apple's Vision Kit** for document scanning on iOS, which provides:
- Advanced document detection and analysis
- Precise edge detection and perspective correction
- Seamless integration with the iOS camera
- Optimized performance for Apple devices

#### Requirements
This plugin requires iOS 13.0 or later. Add the following to your `ios/Runner/Info.plist`:

```xml
<key>NSCameraUsageDescription</key>
<string>Camera access is required to scan documents</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Photo library access is required to save scanned documents</string>
```

## 📝 Notes

- For best results, ensure good lighting when scanning documents
- The scanner works best with documents that have good contrast
- On Android, Google Play Services must be installed and up-to-date for ML Kit to function
- On iOS, Vision Kit provides native document scanning capabilities
- Both ML Kit and Vision Kit process images on-device for enhanced privacy

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 📬 Get in Touch

Have questions or suggestions? Feel free to open an issue or reach out to us!
