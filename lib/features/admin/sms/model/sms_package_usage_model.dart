class SmsPackageUsageModel {
  final int estimatedRemaining;
  final int packCapacity;
  final String? simNumber;
  final String networkOperator;

  const SmsPackageUsageModel({
    required this.estimatedRemaining,
    required this.packCapacity,
    this.simNumber,
    required this.networkOperator,
  });

  factory SmsPackageUsageModel.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] is Map ? json['stats'] as Map : {};
    final pkg = json['package'] is Map ? json['package'] as Map : {};

    return SmsPackageUsageModel(
      estimatedRemaining: (stats['estimatedRemaining'] as num?)?.toInt() ?? 850,
      packCapacity: (stats['capacity'] as num?)?.toInt() ?? 850,
      simNumber: pkg['sim_number']?.toString(),
      networkOperator: (pkg['network_operator']?.toString() ?? 'NCELL').toUpperCase(),
    );
  }
}
