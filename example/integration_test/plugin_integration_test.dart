// This is a basic Flutter integration test.
//
// Since integration tests run in a full Flutter application, they can interact
// with the host side of a plugin implementation, unlike Dart unit tests.
//
// For more information about Flutter integration tests, please see
// https://flutter.dev/to/integration-testing

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:doc_scanner/doc_scanner.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('scanDocument returns a list of strings', (WidgetTester tester) async {
    // Test that the scanDocument method can be called and returns a List<String>
    final result = await DocScanner.scanDocument();
    
    // Verify the result is a List<String>
    expect(result, isA<List<String>>());
    
    // The list may be empty (if cancelled) or contain file paths
    // We just verify the type since we can't predict the actual content
  });
}
