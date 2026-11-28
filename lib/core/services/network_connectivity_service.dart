import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../features/attendance/service/attendance_sync_service.dart';

class NetworkConnectivityProvider extends ChangeNotifier {
  final Connectivity _connectivity = Connectivity();
  final AttendanceSyncService _attendanceSyncService = AttendanceSyncService();
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  Timer? _heartbeatTimer;

  bool _isOnline = true;
  bool _hasNetworkInterface = true;
  bool get isOnline => _isOnline;

  NetworkConnectivityProvider() {
    _initConnectivity();
    _startHeartbeat();
  }

  void _startHeartbeat() {
    // Check actual internet connectivity every 10 seconds when a network interface is active.
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (_hasNetworkInterface) {
        checkActualInternet();
      }
    });
  }

  Future<void> _initConnectivity() async {
    // 1. Try native connectivity_plus safely
    try {
      final results = await _connectivity.checkConnectivity();
      _updateConnectionStatus(results);

      _subscription = _connectivity.onConnectivityChanged.listen(
        _updateConnectionStatus,
        onError: (err) {
          debugPrint("⚠️ [NetworkConnectivity] Platform stream error: $err");
          // Fallback to pure Dart check
          checkActualInternet();
        },
      );
    } catch (e) {
      debugPrint(
        "⚠️ [NetworkConnectivity] Native plugin not registered yet: $e. Falling back to pure Dart lookup.",
      );
      checkActualInternet();
    }
  }

  int _consecutiveFailures = 0;

  void _updateConnectionStatus(List<ConnectivityResult> results) {
    _hasNetworkInterface = results.any(
      (r) =>
          r == ConnectivityResult.mobile ||
          r == ConnectivityResult.wifi ||
          r == ConnectivityResult.ethernet ||
          r == ConnectivityResult.vpn,
    );

    if (!_hasNetworkInterface) {
      _consecutiveFailures = 2;
      _setOnline(false);
    } else {
      checkActualInternet();
    }
  }

  /// Multi-target internet verification with direct IP socket probes and DNS fallbacks.
  /// Eliminates false "offline" alarms caused by carrier DNS latency or temporary packet jitter.
  Future<bool> checkActualInternet() async {
    try {
      // 1. Ultra-fast direct IP socket probe to Cloudflare 1.1.1.1 port 53 (Bypasses DNS resolution)
      final socket = await Socket.connect(
        '1.1.1.1',
        53,
        timeout: const Duration(seconds: 2),
      );
      socket.destroy();
      _consecutiveFailures = 0;
      _setOnline(true);
      return true;
    } catch (_) {
      // 2. Secondary IP probe to Google DNS 8.8.8.8
      try {
        final socket2 = await Socket.connect(
          '8.8.8.8',
          53,
          timeout: const Duration(seconds: 2),
        );
        socket2.destroy();
        _consecutiveFailures = 0;
        _setOnline(true);
        return true;
      } catch (_) {}

      // 3. Fallback to domain DNS lookup
      try {
        final lookup = await InternetAddress.lookup(
          'google.com',
        ).timeout(const Duration(seconds: 3));
        if (lookup.isNotEmpty && lookup[0].rawAddress.isNotEmpty) {
          _consecutiveFailures = 0;
          _setOnline(true);
          return true;
        }
      } catch (_) {}

      // Require 2 consecutive failed probes before toggling to offline to avoid false alarms
      _consecutiveFailures++;
      if (_consecutiveFailures >= 2) {
        _setOnline(false);
        return false;
      }
      return _isOnline;
    }
  }

  void _setOnline(bool value) {
    if (_isOnline != value) {
      final wasOffline = !_isOnline;
      _isOnline = value;
      notifyListeners();

      if (wasOffline && value) {
        // Reconnected to internet! Trigger background sync of any queued offline attendance
        debugPrint(
          "📶 [NetworkConnectivity] Internet connection restored. Triggering offline sync...",
        );
        _attendanceSyncService.syncPendingQueue();
      }
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _heartbeatTimer?.cancel();
    super.dispose();
  }
}
