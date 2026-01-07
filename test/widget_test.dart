import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:libertytask/app.dart';

void main() {
  testWidgets('App loads and displays header', (WidgetTester tester) async {
    // Build our app with ProviderScope and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: LibertyTaskApp(),
      ),
    );

    // Verify that the app header is displayed
    expect(find.text('Liberty Task'), findsOneWidget);
  });
}
