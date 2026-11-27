import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sikshya_nexa/core/storage/local_storage_service.dart';
import 'package:sikshya_nexa/core/storage/secure_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocalStorage & Session Persistence Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('LocalStorage saves and retrieves data across calls', () async {
      final storage = LocalStorage();

      expect(await storage.getData('has_seen_onboarding'), isNull);

      await storage.saveData('has_seen_onboarding', 'true');
      expect(await storage.getData('has_seen_onboarding'), 'true');

      await storage.saveData('token', 'sample_jwt_token_123');
      expect(await storage.getData('token'), 'sample_jwt_token_123');

      await storage.saveData('roleCode', 'STUDENT');
      expect(await storage.getData('roleCode'), 'STUDENT');
    });

    test('LocalStorage clearAll preserves has_seen_onboarding', () async {
      final storage = LocalStorage();
      await storage.saveData('has_seen_onboarding', 'true');
      await storage.saveData('token', 'test_token');
      await storage.saveData('roleCode', 'TEACHER');

      await storage.clearAll();

      // Onboarding seen flag should be preserved so user goes straight to login
      expect(await storage.getData('has_seen_onboarding'), 'true');
      // Auth tokens and roles should be cleared
      expect(await storage.getData('token'), isNull);
      expect(await storage.getData('roleCode'), isNull);
    });

    test('SecureStorageService reads and writes keys', () async {
      final secure = SecureStorageService();
      await secure.init();

      secure.write('token', 'secure_token_abc');
      expect(secure.read('token'), 'secure_token_abc');
    });
  });
}
