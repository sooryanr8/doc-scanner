import 'package:flutter/services.dart';

/// A document scanner plugin that provides document scanning capabilities.
class DocScanner {
  static const MethodChannel _channel = MethodChannel('doc_scanner');

  /// Opens the native document scanner.
  /// 
  /// This method will open the native document scanner UI. The plugin assumes
  /// that the necessary permissions have already been granted by the calling app.
  /// 
  /// Throws a [PlatformException] if:
  /// - The platform is not supported
  /// - There's an error during scanning
  /// 
  /// Returns a list of file paths (JPG/PNG) or empty if cancelled.
  static Future<List<String>> scanDocument() async {
    try {
      final result = await _channel.invokeMethod<List>('scanDocument');
      return result?.cast<String>() ?? [];
    } on PlatformException catch (e) {
      // Re-throw the platform exception with additional context
      throw PlatformException(
        code: e.code,
        message: 'Failed to scan document: ${e.message}',
        details: e.details,
        stacktrace: e.stacktrace,
      );
    } catch (e) {
      throw PlatformException(
        code: 'UNKNOWN_ERROR',
        message: 'An unknown error occurred while scanning document: $e',
      );
    }
  }
}
