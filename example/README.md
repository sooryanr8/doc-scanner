# Document Scanner Example

A Flutter application demonstrating how to use the `doc_scanner` plugin to scan documents using the device's camera. This example shows how to integrate document scanning capabilities powered by **ML Kit (Android)** and **Vision Kit (iOS)** with proper permission handling for both platforms.

## Features

- Scan documents using the device's camera with native performance
- Powered by **Google's ML Kit** on Android and **Apple's Vision Kit** on iOS
- Preview scanned documents with high-quality processing
- Save scanned images to temporary storage
- Handles camera and storage permissions with user-friendly dialogs
- Graceful error handling for various scenarios
- Cross-platform support (Android/iOS)

## Prerequisites

- Flutter SDK (latest stable version)
- Android Studio / Xcode (for running on physical devices)
- A physical device or emulator with a camera
- **For Android**: Google Play Services (version 20.34.00 or higher)
- **For iOS**: iOS 13.0 or later

## Getting Started

### 1. Clone the repository
```bash
git clone <repository-url>
cd doc_scanner/example
```

### 2. Install dependencies
```bash
flutter pub get
```

### 3. Run the app
```bash
flutter run
```

## How to Use

1. Launch the app on your device/emulator
2. When prompted, grant camera and storage permissions
3. Tap the "Scan Document" button to open the camera
4. Position your document within the camera frame
5. The scanner will automatically detect document edges
6. Adjust the corners if needed (if supported by the native scanner)
7. Confirm the scan
8. View the scanned document in the preview area

## Technical Details

### Android
This example uses **Google's ML Kit** for document scanning, which provides:
- Fast and accurate document detection
- Edge detection and perspective correction
- High-quality image processing
- On-device processing for privacy

### iOS
This example uses **Apple's Vision Kit** for document scanning, which provides:
- Advanced document detection and analysis
- Precise edge detection and perspective correction
- Seamless integration with the iOS camera
- Optimized performance for Apple devices

## Dependencies

- `doc_scanner`: The main plugin for document scanning functionality
- `path_provider`: For handling file paths and temporary storage
- `permission_handler`: For managing runtime permissions

## Permission Handling

This example includes comprehensive permission handling for both platforms:

- **Camera Permission**: Required to access the device's camera
- **Storage/Photos Permission**: Required to save and access scanned documents

### Handling Denied Permissions

If the user denies any required permission:
1. A dialog will explain why the permission is needed
2. The user can choose to open app settings to grant the permission
3. The app will handle the permission flow gracefully

## Platform-Specific Setup

### Android

#### Google Play Services
This example requires Google Play Services (version 20.34.00 or higher). Ensure your device/emulator has:
1. Google Play Services updated via Google Play Store
2. A Google Play-enabled system image if using an emulator

#### Permissions
Add these permissions to `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-feature android:name="android.hardware.camera" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="32" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" android:maxSdkVersion="28" />
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
```

### iOS

#### Requirements
- iOS 13.0 or later
- Camera and Photo Library access permissions

#### Permissions
Add these to your `ios/Runner/Info.plist`:

```xml
<key>NSCameraUsageDescription</key>
<string>We need access to your camera to scan documents</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>We need access to your photo library to save scanned documents</string>
<key>NSPhotoLibraryAddUsageDescription</key>
<string>We need access to save scanned documents to your photo library</string>
```

## Troubleshooting

### Common Issues

1. **Google Play Services not available (Android)**:
   - Ensure Google Play Services is installed and up to date
   - Use a Google Play-enabled system image for emulators
   - Check logs for specific version requirements

2. **Camera not working**:
   - Ensure the app has camera permissions
   - Try restarting the app after granting permissions
   - Check if another app is using the camera

3. **Document not detected**:
   - Ensure good lighting conditions
   - Place the document on a contrasting surface
   - Keep the document flat and within the frame

4. **Build errors**:
   - Run `flutter clean` and `flutter pub get`
   - Ensure all Android SDK and build tools are up to date
   - For iOS, run `pod install` in the `ios` directory

## Notes

- For best results, scan documents in well-lit conditions
- The scanner works best with documents that have clear edges and good contrast
- Both ML Kit (Android) and Vision Kit (iOS) process images on-device for enhanced privacy
- Performance may vary based on device capabilities and document quality
