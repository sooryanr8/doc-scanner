import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:doc_scanner/doc_scanner.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

void main() => runApp(const MyApp());

/// Root widget of the application.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MyHomePage(),
    );
  }
}

/// Home screen of the document scanner app.
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  Uint8List? _imageBytes;
  String? _imageLocation;
  String? _errorMessage;
  bool _isLoading = false;

  /// Checks and requests necessary permissions for the app.
  Future<bool> _checkAndRequestPermissions() async {
    if (Platform.isIOS) {
      // ✅ VisionKit (via doc_scanner) will request Camera permission automatically.
      // No need for manual checks here.
      return true;
    }

    try {
      // ANDROID flow
      var cameraStatus = await Permission.camera.status;
      if (cameraStatus.isDenied) {
        cameraStatus = await Permission.camera.request();
      }

      var storageStatus = await Permission.storage.status;
      if (storageStatus.isDenied) {
        storageStatus = await Permission.storage.request();
      }

      var photosStatus = await Permission.photos.status;
      if (photosStatus.isDenied) {
        photosStatus = await Permission.photos.request();
      }

      return cameraStatus.isGranted &&
          (storageStatus.isGranted || photosStatus.isGranted);
    } catch (e) {
      setState(() => _errorMessage = 'Permission error: $e');
      return false;
    }
  }

  /// Shows a dialog when permissions are denied
  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Permissions Required'),
        content: const Text(
          'Camera and storage/photos permissions are required to scan documents. '
              'Please enable them in app settings.',
        ),
        actions: <Widget>[
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          TextButton(
            child: const Text('Open Settings'),
            onPressed: () {
              openAppSettings();
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }

  /// Triggers the document scanner and handles preview.
  Future<void> _scanAndPreview() async {
    final hasPermission = await _checkAndRequestPermissions();
    if (!hasPermission) {
      _showPermissionDeniedDialog();
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _imageBytes = null;
      _imageLocation = null;
    });

    try {
      final files = await DocScanner.scanDocument();

      if (files.isNotEmpty) {
        final fileUri = files.first;
        _imageLocation = fileUri;

        Uint8List bytes;

        final file = File.fromUri(Uri.parse(fileUri));
        if (await file.exists()) {
          bytes = await file.readAsBytes();
        } else {
          bytes = await _getBytesFromUri(fileUri);
        }

        setState(() {
          _imageBytes = bytes;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } on PlatformException catch (e) {
      if (e.message == null || !e.message!.contains('cancelled')) {
        setState(() => _errorMessage = 'Scanner error: ${e.message}');
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _errorMessage = 'Unexpected error: $e');
    } finally {
      if (_errorMessage == null) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<Uint8List> _getBytesFromUri(String uri) async {
    try {
      if (uri.startsWith('content://')) {
        final tempDir = await getTemporaryDirectory();
        final tempFile = File('${tempDir.path}/scanned_doc.jpg');

        final sourceFile = File(uri);
        await sourceFile.copy(tempFile.path);

        return await tempFile.readAsBytes();
      } else {
        final file = File(Uri.parse(uri).toFilePath());
        return await file.readAsBytes();
      }
    } catch (e) {
      throw Exception('Failed to read file: $e');
    }
  }

  /// Builds the modern preview UI.
  Widget _buildPreview() {
    if (_isLoading) {
      return const CircularProgressIndicator(strokeWidth: 3);
    }

    if (_errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          _errorMessage!,
          style: const TextStyle(color: Colors.red, fontSize: 16),
          textAlign: TextAlign.center,
        ),
      );
    }

    if (_imageBytes != null) {
      return Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Card(
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              clipBehavior: Clip.antiAlias,
              child: AspectRatio(
                aspectRatio: 3 / 4,
                child: Image.memory(
                  _imageBytes!,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_imageLocation != null)
              SelectableText(
                '📂 Saved at: $_imageLocation',
                style: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _scanAndPreview,
              icon: const Icon(Icons.add_a_photo),
              label: const Text("Scan Another"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                padding:
                const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                elevation: 6,
              ),
            ),
          ],
        ),
      );
    }

    // Initial UI (when no scan yet)
    return Column(
      children: [
        const Icon(Icons.insert_drive_file,
            size: 80, color: Colors.deepPurple),
        const SizedBox(height: 20),
        const Text(
          "No document scanned yet",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 30),
        ElevatedButton.icon(
          onPressed: _scanAndPreview,
          icon: const Icon(Icons.camera_alt),
          label: const Text("Scan Document"),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
            textStyle: const TextStyle(fontSize: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            elevation: 5,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "📑 Document Scanner",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepPurple, Colors.indigo],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: _buildPreview(),
        ),
      ),
    );
  }
}
