import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import '../model/sms_delivery_ack_dto.dart';
import '../model/sms_pending_message_model.dart';
import '../model/sms_relay_activity_log.dart';
import '../repo/sms_relay_repo.dart';

class SmsGatewayRelayProvider extends ChangeNotifier {
  final SmsRelayRepo _repo;

  SmsGatewayRelayProvider({SmsRelayRepo? repo})
      : _repo = repo ?? SmsRelayRepo();

  // Relay State
  bool _isRelayActive = false;
  String _pairingKey = '';
  String _simNumber = '';
  String _networkOperator = 'NCELL';
  int _simSlot = 1;
  int _relayedToday = 0;
  int _estimatedRemaining = 850;
  int _packCapacity = 850;
  bool _isLoading = true;
  bool _isManualSyncing = false;
  bool _isProcessingQueue = false;
  bool _isSendingTest = false;
  DateTime? _lastHeartbeatTime;
  Timer? _heartbeatTimer;
  bool _disposed = false;

  // Deduplication cache & live event logs
  final List<String> _processedMessageIds = [];
  final List<SmsRelayActivityLog> _recentActivityLogs = [];

  // Getters
  bool get isRelayActive => _isRelayActive;
  String get pairingKey => _pairingKey;
  String get simNumber => _simNumber;
  String get networkOperator => _networkOperator;
  int get simSlot => _simSlot;
  int get relayedToday => _relayedToday;
  int get estimatedRemaining => _estimatedRemaining;
  int get packCapacity => _packCapacity;
  bool get isLoading => _isLoading;
  bool get isManualSyncing => _isManualSyncing;
  bool get isProcessingQueue => _isProcessingQueue;
  bool get isSendingTest => _isSendingTest;
  DateTime? get lastHeartbeatTime => _lastHeartbeatTime;
  List<SmsRelayActivityLog> get recentActivityLogs =>
      List.unmodifiable(_recentActivityLogs);

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _heartbeatTimer?.cancel();
    super.dispose();
  }

  /// Initialize state from SharedPreferences and fetch platform usage stats
  Future<void> init({String defaultPairingKey = ''}) async {
    _isLoading = true;
    _safeNotify();

    try {
      final prefs = await _repo.loadPreferences();
      _isRelayActive = prefs['isRelayActive'] as bool? ?? false;
      _pairingKey = prefs['pairingKey'] as String? ?? '';
      _simNumber = prefs['simNumber'] as String? ?? '';
      _networkOperator = prefs['networkOperator'] as String? ?? 'NCELL';
      _simSlot = prefs['simSlot'] as int? ?? 1;
      _relayedToday = prefs['relayedToday'] as int? ?? 0;

      if (_pairingKey.isEmpty && defaultPairingKey.isNotEmpty) {
        _pairingKey = defaultPairingKey;
      }

      await fetchUsage();

      if (_isRelayActive) {
        startHeartbeat('OFFICE');
      }
    } catch (e) {
      debugPrint('[SmsGatewayRelayProvider] Init error: $e');
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  /// Fetch school SIM package usage and remaining balance
  Future<void> fetchUsage() async {
    try {
      final usage = await _repo.fetchSimUsage();
      if (usage != null) {
        _estimatedRemaining = usage.estimatedRemaining;
        _packCapacity = usage.packCapacity;
        if (_simNumber.isEmpty && usage.simNumber != null) {
          _simNumber = usage.simNumber!;
        }
        if (usage.networkOperator.isNotEmpty) {
          _networkOperator = usage.networkOperator;
        }
        _safeNotify();
      }
    } catch (e) {
      debugPrint('[SmsGatewayRelayProvider] Error fetching usage: $e');
    }
  }

  /// Set operator locally
  void setNetworkOperator(String op) {
    if (_networkOperator != op) {
      _networkOperator = op;
      _safeNotify();
    }
  }

  /// Set SIM slot locally
  void setSimSlot(int slot) {
    if (_simSlot != slot) {
      _simSlot = slot;
      _safeNotify();
    }
  }

  /// Start periodic background heartbeat timer
  void startHeartbeat(String userId) {
    _heartbeatTimer?.cancel();
    sendHeartbeat(isManual: false, userId: userId);
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      sendHeartbeat(isManual: false, userId: userId);
    });
  }

  /// Stop background heartbeat
  void stopHeartbeat() {
    _heartbeatTimer?.cancel();
  }

  /// Send heartbeat ping and process pending outbox queue
  Future<bool> sendHeartbeat({
    bool isManual = false,
    required String userId,
  }) async {
    if (_isProcessingQueue) return false;

    if (isManual) {
      _isManualSyncing = true;
      _safeNotify();
    }

    try {
      final key = _pairingKey.trim();
      final devId = 'MOB-$userId-SLOT-$_simSlot';

      final res = await _repo.sendHeartbeat(
        pairingKey: key,
        deviceId: devId,
        gatewayName: 'School Mobile Relay ($_networkOperator)',
        simNumber: _simNumber,
        networkOperator: _networkOperator,
        simSlot: _simSlot,
        isRelayActive: _isRelayActive,
      );

      _lastHeartbeatTime = DateTime.now();

      final pendingList = res['pending_sms'] as List<SmsPendingMessageModel>?;
      if (_isRelayActive && pendingList != null && pendingList.isNotEmpty) {
        await _processPendingQueue(pendingList, userId: userId);
      }

      _safeNotify();
      return res['success'] == true;
    } catch (e) {
      debugPrint('[SmsGatewayRelayProvider] Heartbeat error: $e');
      return false;
    } finally {
      if (isManual) {
        _isManualSyncing = false;
        _safeNotify();
      }
    }
  }

  /// Process pending messages batch through native device SIM
  Future<int> _processPendingQueue(
    List<SmsPendingMessageModel> pendingList, {
    required String userId,
  }) async {
    if (_isProcessingQueue) return 0;
    _isProcessingQueue = true;
    final List<SmsDeliveryAckDto> acks = [];
    int deliveredBatchCount = 0;

    try {
      for (final item in pendingList) {
        if (item.id.isEmpty ||
            item.recipientPhone.isEmpty ||
            item.message.isEmpty) {
          continue;
        }

        if (_processedMessageIds.contains(item.id)) {
          acks.add(SmsDeliveryAckDto(id: item.id, status: 'DELIVERED'));
          continue;
        }

        // Bound deduplication cache to 200 items to prevent memory leaks
        _processedMessageIds.add(item.id);
        if (_processedMessageIds.length > 200) {
          _processedMessageIds.removeAt(0);
        }

        try {
          await _repo.sendNativeSms(
            phone: item.recipientPhone,
            message: item.message,
            simSlot: _simSlot,
          );

          acks.add(SmsDeliveryAckDto(id: item.id, status: 'DELIVERED'));
          _relayedToday += 1;
          _estimatedRemaining = (_estimatedRemaining - 1).clamp(0, 999999);
          deliveredBatchCount++;

          _addActivityLog(item.recipientPhone, 'DELIVERED', item.message);
        } catch (e) {
          acks.add(
            SmsDeliveryAckDto(
              id: item.id,
              status: 'FAILED',
              error: e.toString(),
            ),
          );
          _addActivityLog(item.recipientPhone, 'FAILED', e.toString());
        }

        // Throttle 350ms between SMS dispatches to avoid carrier flood
        await Future.delayed(const Duration(milliseconds: 350));
      }

      if (acks.isNotEmpty) {
        await _repo.saveRelayedCount(_relayedToday);

        final key = _pairingKey.trim();
        final devId = 'MOB-$userId-SLOT-$_simSlot';
        await _repo.sendDeliveryAcks(
          pairingKey: key,
          deviceId: devId,
          acks: acks,
        );

        _safeNotify();
      }
    } catch (e) {
      debugPrint('[SmsGatewayRelayProvider] Queue processing error: $e');
    } finally {
      _isProcessingQueue = false;
    }

    return deliveredBatchCount;
  }

  void _addActivityLog(String phone, String status, String note) {
    _recentActivityLogs.insert(
      0,
      SmsRelayActivityLog(
        time: DateTime.now(),
        phone: phone,
        status: status,
        note: note,
      ),
    );
    if (_recentActivityLogs.length > 20) {
      _recentActivityLogs.removeLast();
    }
    _safeNotify();
  }

  /// Toggle Relay ON / OFF
  Future<Map<String, dynamic>> toggleRelay(
    bool val, {
    required String pairingKey,
    required String simNumber,
    required String userId,
  }) async {
    if (val) {
      if (pairingKey.trim().isEmpty) {
        return {
          'success': false,
          'message': 'Please enter a Gateway Pairing Key before activating relay.',
        };
      }

      final status = await Permission.sms.request();
      if (!status.isGranted) {
        return {
          'success': false,
          'message': 'SMS permission is required to send messages via this device.',
        };
      }
    }

    _pairingKey = pairingKey.trim();
    _simNumber = simNumber.trim();
    _isRelayActive = val;

    await _repo.savePreferences(
      isRelayActive: val,
      pairingKey: _pairingKey,
      simNumber: _simNumber,
      networkOperator: _networkOperator,
      simSlot: _simSlot,
    );

    if (val) {
      startHeartbeat(userId);
    } else {
      stopHeartbeat();
      sendHeartbeat(isManual: false, userId: userId); // Notify server offline
    }

    _safeNotify();
    return {
      'success': true,
      'message': val
          ? 'SMS Gateway Relay enabled. Connected & listening for web dispatches.'
          : 'SMS Gateway Relay paused. Web dispatches will use Cloud API fallback.',
    };
  }

  /// Save and sync configuration
  Future<bool> saveSettings({
    required String pairingKey,
    required String simNumber,
    required String networkOperator,
    required int simSlot,
    required String userId,
  }) async {
    _pairingKey = pairingKey.trim();
    _simNumber = simNumber.trim();
    _networkOperator = networkOperator;
    _simSlot = simSlot;

    await _repo.savePreferences(
      isRelayActive: _isRelayActive,
      pairingKey: _pairingKey,
      simNumber: _simNumber,
      networkOperator: _networkOperator,
      simSlot: _simSlot,
    );

    if (_isRelayActive) {
      await sendHeartbeat(isManual: true, userId: userId);
    }

    _safeNotify();
    return true;
  }

  /// Send direct test SMS
  Future<Map<String, dynamic>> sendDirectTestSms({
    required String phone,
    required String message,
  }) async {
    final cleanPhone = phone.trim();
    final cleanMsg = message.trim();

    if (cleanPhone.isEmpty || cleanMsg.isEmpty) {
      return {
        'success': false,
        'message': 'Please provide recipient mobile number and message.',
      };
    }

    _isSendingTest = true;
    _safeNotify();

    try {
      bool sentDirectly = false;
      try {
        final res = await _repo.sendNativeSms(
          phone: cleanPhone,
          message: cleanMsg,
          simSlot: _simSlot,
        );
        if (res) {
          sentDirectly = true;
          _relayedToday += 1;
          await _repo.saveRelayedCount(_relayedToday);
          _addActivityLog(cleanPhone, 'DELIVERED', 'Direct test SMS');
          _safeNotify();
          return {
            'success': true,
            'message': 'Test SMS transmitted directly via native SIM!',
          };
        }
      } catch (_) {
        sentDirectly = false;
      }

      if (!sentDirectly) {
        final uri = Uri.parse(
          'sms:$cleanPhone?body=${Uri.encodeComponent(cleanMsg)}',
        );
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);
          _relayedToday += 1;
          await _repo.saveRelayedCount(_relayedToday);
          _addActivityLog(cleanPhone, 'LAUNCHED_APP', 'Opened device SMS app');
          _safeNotify();
          return {
            'success': true,
            'message': 'Dispatched via device SMS app.',
          };
        } else {
          return {
            'success': false,
            'message': 'Could not open device SMS app.',
          };
        }
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to trigger SMS: $e',
      };
    } finally {
      _isSendingTest = false;
      _safeNotify();
    }

    return {'success': false, 'message': 'Unknown error occurred.'};
  }
}
