import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sikshya_nexa/core/network/t_http_helper.dart';
import 'package:sikshya_nexa/core/storage/secure_storage_service.dart';
import '../model/sms_delivery_ack_dto.dart';
import '../model/sms_package_usage_model.dart';
import '../model/sms_pending_message_model.dart';

class SmsRelayService {
  final THttpHelper _http;
  static const MethodChannel _relayChannel =
      MethodChannel('com.nexaedu/sms_relay');

  SmsRelayService({THttpHelper? http}) : _http = http ?? THttpHelper();

  /// 1. Fetch school SIM package usage and remaining balance from platform
  Future<SmsPackageUsageModel?> fetchUsage() async {
    try {
      final res = await _http.get('/platform/sms/packages');
      if (res.isSuccess && res.data != null && res.data is Map) {
        final root = Map<String, dynamic>.from(res.data as Map);
        final payload = root['data'] is Map
            ? Map<String, dynamic>.from(root['data'] as Map)
            : root;
        return SmsPackageUsageModel.fromJson(payload);
      }
    } catch (e) {
      debugPrint('[SmsRelayService] Error fetching SIM usage: $e');
    }
    return null;
  }

  /// 2. Post heartbeat ping to gateway endpoint and retrieve pending messages
  Future<Map<String, dynamic>> sendHeartbeat({
    required String pairingKey,
    required String deviceId,
    required String gatewayName,
    required String simNumber,
    required String networkOperator,
    required int simSlot,
    required bool isRelayActive,
  }) async {
    final res = await _http.post('/platform/sms/gateway', data: {
      'pairing_key': pairingKey,
      'device_id': deviceId,
      'gateway_name': gatewayName,
      'sim_number': simNumber,
      'network_operator': networkOperator,
      'sim_slot': simSlot,
      'status': isRelayActive ? 'ONLINE' : 'OFFLINE',
    });

    final List<SmsPendingMessageModel> pendingMessages = [];

    if (res.isSuccess && res.data != null && res.data is Map) {
      final Map resMap = res.data as Map;
      final rawPending = resMap['pending_sms'];
      if (rawPending is List) {
        for (final item in rawPending) {
          if (item is Map) {
            pendingMessages.add(
              SmsPendingMessageModel.fromJson(Map<String, dynamic>.from(item)),
            );
          }
        }
      }
    }

    return {
      'success': res.isSuccess,
      'pending_sms': pendingMessages,
      'raw': res.data,
    };
  }

  /// 3. Send batch delivery acknowledgements back to platform
  Future<bool> sendDeliveryAcks({
    required String pairingKey,
    required String deviceId,
    required List<SmsDeliveryAckDto> acks,
  }) async {
    try {
      final res = await _http.post('/platform/sms/gateway', data: {
        'pairing_key': pairingKey,
        'device_id': deviceId,
        'status': 'ONLINE',
        'acks': acks.map((a) => a.toJson()).toList(),
      });
      return res.isSuccess;
    } catch (e) {
      debugPrint('[SmsRelayService] Error sending acks: $e');
      return false;
    }
  }

  /// 4. Dispatch SMS via Android native SmsManager method channel
  Future<bool> sendNativeSms({
    required String phone,
    required String message,
    required int simSlot,
  }) async {
    try {
      final res = await _relayChannel.invokeMethod('sendSms', {
        'phone': phone,
        'message': message,
        'simSlot': simSlot,
      });
      return res == true;
    } catch (e) {
      debugPrint('[SmsRelayService] Error sending native SMS: $e');
      rethrow;
    }
  }

  /// 5. Load persisted relay settings from SharedPreferences & SecureStorage
  Future<Map<String, dynamic>> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final pairingKey =
        await SecureStorageService().readAsync('nexa_sms_pairing_key') ?? '';
    return {
      'isRelayActive': prefs.getBool('nexa_sms_relay_active') ?? false,
      'pairingKey': pairingKey,
      'simNumber': prefs.getString('nexa_sms_relay_sim') ?? '',
      'networkOperator':
          prefs.getString('nexa_sms_relay_operator') ?? 'NCELL',
      'simSlot': prefs.getInt('nexa_sms_relay_slot') ?? 1,
      'relayedToday': prefs.getInt('nexa_sms_relayed_today') ?? 0,
    };
  }

  /// 6. Save persisted relay settings to SharedPreferences & SecureStorage
  Future<void> savePreferences({
    required bool isRelayActive,
    required String pairingKey,
    required String simNumber,
    required String networkOperator,
    required int simSlot,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('nexa_sms_relay_active', isRelayActive);
    await SecureStorageService().write('nexa_sms_pairing_key', pairingKey);
    await prefs.setString('nexa_sms_relay_sim', simNumber);
    await prefs.setString('nexa_sms_relay_operator', networkOperator);
    await prefs.setInt('nexa_sms_relay_slot', simSlot);
  }

  /// 7. Update count of SMS relayed today in SharedPreferences
  Future<void> saveRelayedCount(int count) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('nexa_sms_relayed_today', count);
  }
}
