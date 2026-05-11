import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'doc_scanner_method_channel.dart';

abstract class DocScannerPlatform extends PlatformInterface {
  /// Constructs a DocScannerPlatform.
  DocScannerPlatform() : super(token: _token);

  static final Object _token = Object();

  static DocScannerPlatform _instance = MethodChannelDocScanner();

  /// The default instance of [DocScannerPlatform] to use.
  ///
  /// Defaults to [MethodChannelDocScanner].
  static DocScannerPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [DocScannerPlatform] when
  /// they register themselves.
  static set instance(DocScannerPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  /// Scans a document using the device's camera
  Future<List<String>> scanDocument() {
    throw UnimplementedError('scanDocument() has not been implemented.');
  }
}
