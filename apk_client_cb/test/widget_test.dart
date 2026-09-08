import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apk_client_cb/main.dart';

void main() {
  testWidgets('Client app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: CooperativaClientApp(),
      ),
    );

    expect(find.byType(CooperativaClientApp), findsOneWidget);
  });
}
