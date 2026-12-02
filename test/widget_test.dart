// Apni Duniya smoke test.
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:apni_duniya/main.dart';
import 'package:apni_duniya/state/app_state.dart';

void main() {
  testWidgets('App boots to splash', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(create: (_) => AppState(), child: const ApniDuniyaApp()),
    );
    expect(find.text('APNI DUNIYA'), findsOneWidget);
  });
}
