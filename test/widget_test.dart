import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sikshya_nexa/app.dart';
import 'package:sikshya_nexa/features/auth/presentation/screens/explore_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  testWidgets('SikshyaNexa startup flow reaches dashboard', (tester) async {
    await tester.pumpWidget(const SikshyaNexaApp());

    expect(
      find.text('Smart Education for the Next Generation'),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.byType(PageView), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('onboarding_primary_button')));
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.byKey(const ValueKey('onboarding_skip_button')));
    await tester.pumpAndSettle();

    expect(find.byType(ExploreScreen), findsOneWidget);
    expect(find.text('Login to Portal'), findsOneWidget);
    expect(
      find.text('Accounts are created by your school administration'),
      findsOneWidget,
    );
  });
}
