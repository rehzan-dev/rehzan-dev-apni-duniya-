import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:apni_duniya/state/app_state.dart';
import 'package:apni_duniya/data/levels.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test(
    'Leave clears membership even after restoring an owned family',
    () async {
      final s = AppState();
      await s.signIn(name: 'Owner');
      expect(s.createFamily('Family A'), isNull);
      await Future<void>.delayed(Duration.zero);
      s.leaveFamily();
      await Future<void>.delayed(Duration.zero);
      final reloaded = AppState();
      await reloaded.restoreSession();
      expect(reloaded.myFamily, isNull);
      expect(reloaded.demoFamilies.single.members, isEmpty);
      expect(reloaded.demoFamilies.single.owner.id, s.currentUser!.id);
    },
  );
  test(
    'Preserve saved order on ties and only restore active membership',
    () async {
      SharedPreferences.setMockInitialValues({
        'user_id': 'QA',
        'user_name': 'Owner',
        'custom_families': ['custom-3|C', 'custom-2|B | family', 'custom-1|A'],
        'hoby_family_id': 'custom-2',
      });
      final s = AppState();
      await s.restoreSession();
      expect(s.demoFamilies.map((f) => f.name), ['C', 'B | family', 'A']);
      expect(s.demoFamilies.map((f) => f.members.length), [0, 1, 0]);
      expect(s.myFamily!.id, 'custom-2');
      expect(s.createFamily('New family'), isNull);
      expect(s.demoFamilies.map((f) => f.members.length), [1, 0, 0, 0]);
      await Future<void>.delayed(Duration.zero);
      final reloaded = AppState();
      await reloaded.restoreSession();
      expect(
        reloaded.demoFamilies.map((f) => f.id),
        s.demoFamilies.map((f) => f.id),
      );
      expect(reloaded.demoFamilies.map((f) => f.members.length), [1, 0, 0, 0]);
    },
  );
  test('Both badge palettes darken on each decade, Charm stays lighter', () {
    for (final styles in [wealthLabelStyles, charmLabelStyles]) {
      for (var i = 1; i < styles.length; i++) {
        expect(
          styles[i].label.computeLuminance(),
          lessThan(styles[i - 1].label.computeLuminance()),
        );
        expect(
          styles[i].light.computeLuminance(),
          lessThan(styles[i - 1].light.computeLuminance()),
        );
      }
    }
    for (var i = 0; i < 10; i++) {
      expect(
        charmLabelStyles[i].label.computeLuminance(),
        greaterThan(wealthLabelStyles[i].label.computeLuminance()),
      );
    }
  });
}
