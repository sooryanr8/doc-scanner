import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:doc_scanner/doc_scanner.dart';
import 'package:doc_scanner/doc_scanner_platform_interface.dart';
import 'package:doc_scanner/doc_scanner_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  
  const MethodChannel channel = MethodChannel('doc_scanner');
  final List<MethodCall> log = <MethodCall>[];

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      log.add(methodCall);
      return <String>['/path/to/scanned/document.jpg'];
    });
  });

  tearDown(() {
    log.clear();
  });

  test('Default instance is MethodChannelDocScanner', () {
    expect(DocScannerPlatform.instance, isA<MethodChannelDocScanner>());
  });

  group('scanDocument', () {
    test('returns list of file paths', () async {
      // Call the method
      final result = await DocScanner.scanDocument();

      // Verify the result
      expect(result, isA<List<String>>());
      expect(result.isNotEmpty, true);
      expect(result.first, contains('.jpg'));
      
      // Verify the method was called
      expect(log, hasLength(1));
      expect(log.single.method, 'scanDocument');
    });

    test('handles empty result', () async {
      // Set up a different mock handler for this test
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        return <String>[]; // Return empty list
      });
      
      // Call the method
      final result = await DocScanner.scanDocument();

      // Verify empty list is handled correctly
      expect(result, isA<List<String>>());
      expect(result.isEmpty, true);
    });

    test('handles platform errors', () async {
      // Set up a mock handler that throws an exception
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        throw PlatformException(
          code: 'ERROR_CODE',
          message: 'Test error message',
        );
      });
      
      // Verify the exception is thrown
      expect(
        () => DocScanner.scanDocument(),
        throwsA(isA<PlatformException>()
            .having((e) => e.code, 'code', 'ERROR_CODE')
            .having((e) => e.message, 'message', contains('Test error message'))),
      );
    });
  });
}
