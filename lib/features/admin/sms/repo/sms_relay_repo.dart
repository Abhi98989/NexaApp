import '../model/sms_delivery_ack_dto.dart';
import '../model/sms_package_usage_model.dart';
import '../service/sms_relay_service.dart';

class SmsRelayRepo {
  final SmsRelayService _service;

  SmsRelayRepo({SmsRelayService? service})
      : _service = service ?? SmsRelayService();

  Future<SmsPackageUsageModel?> fetchSimUsage() => _service.fetchUsage();

  Future<Map<String, dynamic>> sendHeartbeat({
    required String pairingKey,
    required String deviceId,
    required String gatewayName,
    required String simNumber,
    required String networkOperator,
    required int simSlot,
    required bool isRelayActive,
  }) =>
      _service.sendHeartbeat(
        pairingKey: pairingKey,
        deviceId: deviceId,
        gatewayName: gatewayName,
        simNumber: simNumber,
        networkOperator: networkOperator,
        simSlot: simSlot,
        isRelayActive: isRelayActive,
      );

  Future<bool> sendDeliveryAcks({
    required String pairingKey,
    required String deviceId,
    required List<SmsDeliveryAckDto> acks,
  }) =>
      _service.sendDeliveryAcks(
        pairingKey: pairingKey,
        deviceId: deviceId,
        acks: acks,
      );

  Future<bool> sendNativeSms({
    required String phone,
    required String message,
    required int simSlot,
  }) =>
      _service.sendNativeSms(
        phone: phone,
        message: message,
        simSlot: simSlot,
      );

  Future<Map<String, dynamic>> loadPreferences() => _service.loadPreferences();

  Future<void> savePreferences({
    required bool isRelayActive,
    required String pairingKey,
    required String simNumber,
    required String networkOperator,
    required int simSlot,
  }) =>
      _service.savePreferences(
        isRelayActive: isRelayActive,
        pairingKey: pairingKey,
        simNumber: simNumber,
        networkOperator: networkOperator,
        simSlot: simSlot,
      );

  Future<void> saveRelayedCount(int count) => _service.saveRelayedCount(count);
}
