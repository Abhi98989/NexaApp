import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sikshya_nexa/core/widgets/in_app_image_viewer.dart';
import 'package:sikshya_nexa/features/profile/presentation/widgets/profile_minimal_widgets.dart';

void main() {
  testWidgets(
    'ProfileSectionGroup renders ListTiles cleanly without ink splash or background assertion',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            backgroundColor: Colors.white,
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ProfileSectionGroup(
                title: 'Preferences & Account',
                children: [
                  ListTile(
                    dense: true,
                    title: const Text('Notification Preferences'),
                    subtitle: const Text('Manage push alerts'),
                    onTap: () {},
                  ),
                  ListTile(
                    dense: true,
                    title: const Text('Help & Support'),
                    subtitle: const Text('Contact administration'),
                    onTap: () {},
                  ),
                  ListTile(
                    dense: true,
                    title: const Text('Sign Out'),
                    subtitle: const Text('Sign out from your account'),
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Notification Preferences'), findsOneWidget);
      expect(find.text('Help & Support'), findsOneWidget);
      expect(find.text('Sign Out'), findsOneWidget);
    },
  );

  test(
    'resolvePreviewablePhotoUrl returns null for null/empty and accepts http URL',
    () {
      expect(resolvePreviewablePhotoUrl(null), isNull);
      expect(resolvePreviewablePhotoUrl(''), isNull);
      expect(resolvePreviewablePhotoUrl('   '), isNull);
      expect(
        resolvePreviewablePhotoUrl('https://example.com/avatar.jpg'),
        'https://example.com/avatar.jpg',
      );
    },
  );

  testWidgets('openProfilePhotoFullscreen pushes InAppImageViewer when tapped', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => GestureDetector(
              onTap: () => openProfilePhotoFullscreen(
                context,
                imageUrl: 'https://example.com/avatar.jpg',
                title: 'Test User',
              ),
              child: const Text('Open Photo'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Photo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(find.byType(InAppImageViewer), findsOneWidget);
    expect(find.text('Test User'), findsOneWidget);
  });
}
