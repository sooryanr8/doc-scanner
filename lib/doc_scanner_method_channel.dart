import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'doc_scanner_platform_interface.dart';

/// An implementation of [DocScannerPlatform] that uses method channels.
class MethodChannelDocScanner extends DocScannerPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('doc_scanner');

  @override
  Future<List<String>> scanDocument() async {
    try {
      final result = await methodChannel.invokeMethod<List<dynamic>>('scanDocument');
      return result?.map((e) => e.toString()).toList() ?? [];
    } on PlatformException catch (e) {
      debugPrint('Failed to scan document: ${e.message}');
      return [];
    }
  }
}
