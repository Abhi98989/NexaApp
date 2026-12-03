import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'app.dart';
import 'core/storage/secure_storage_service.dart';
import 'core/storage/local_storage_service.dart';
import 'core/services/fcm_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    SecureStorageService().init(),
    LocalStorage.init(),
    FCMService.ensureFirebaseReady(),
  ]);

  // Initialize FCM listeners & channels asynchronously so network latency never blocks launch
  unawaited(
    FCMService.initialize().catchError((e) {
      debugPrint("[FCMService] Async init error: $e");
    }),
  );
  runApp(const NexaEduApp());
}
