import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sikshya_nexa/core/constants/app_colors.dart';
import 'package:sikshya_nexa/core/widgets/app_snackbar.dart';
import 'package:sikshya_nexa/features/auth/provider/auth_provider.dart';
import '../model/sms_relay_activity_log.dart';
import '../provider/sms_gateway_relay_provider.dart';

class SmsGatewayRelayScreen extends StatefulWidget {
  const SmsGatewayRelayScreen({super.key});

  @override
  State<SmsGatewayRelayScreen> createState() => _SmsGatewayRelayScreenState();
}

class _SmsGatewayRelayScreenState extends State<SmsGatewayRelayScreen>
    with WidgetsBindingObserver {
  final _pairingKeyController = TextEditingController();
  final _simNumberController = TextEditingController();
  final _testPhoneController = TextEditingController();
  final _testMsgController = TextEditingController(
    text: 'Test message dispatched from NexaEdu School Mobile Relay.',
  );
  bool _initializedControllers = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeScreen();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pairingKeyController.dispose();
    _simNumberController.dispose();
    _testPhoneController.dispose();
    _testMsgController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final provider = context.read<SmsGatewayRelayProvider>();
      if (provider.isRelayActive) {
        final auth = context.read<AuthProvider>();
        final userId = auth.currentUser?.id ?? 'OFFICE';
        provider.sendHeartbeat(isManual: false, userId: userId);
      }
    }
  }

  void _initializeScreen() {
    final auth = context.read<AuthProvider>();
    final provider = context.read<SmsGatewayRelayProvider>();

    String defaultKey = '';
    final instId = auth.currentUser?.institution?.institutionId;
    if (instId != null && instId.length >= 8) {
      defaultKey = 'GW-${instId.substring(0, 8).toUpperCase()}';
    } else if (auth.currentUser?.accountType == 'PLATFORM_USER' ||
        auth.currentUser?.accountType == 'SUPER_ADMIN') {
      defaultKey = 'GW-SUPERADMIN';
    }

    provider.init(defaultPairingKey: defaultKey).then((_) {
      if (mounted && !_initializedControllers) {
        _pairingKeyController.text = provider.pairingKey;
        _simNumberController.text = provider.simNumber;
        _initializedControllers = true;
      }
    });
  }

  String _getEffectiveUserId() {
    final auth = context.read<AuthProvider>();
    return auth.currentUser?.id ?? 'OFFICE';
  }

  Future<void> _handleToggleRelay(bool val) async {
    final provider = context.read<SmsGatewayRelayProvider>();
    final key = _pairingKeyController.text.trim();
    final sim = _simNumberController.text.trim();
    final userId = _getEffectiveUserId();

    final result = await provider.toggleRelay(
      val,
      pairingKey: key,
      simNumber: sim,
      userId: userId,
    );

    if (!mounted) return;

    if (result['success'] == true) {
      if (val) {
        AppSnackbar.showSuccess(context, result['message']);
      } else {
        AppSnackbar.showInfo(context, result['message']);
      }
    } else {
      AppSnackbar.showWarning(context, result['message']);
    }
  }

  Future<void> _handleSaveSettings() async {
    final provider = context.read<SmsGatewayRelayProvider>();
    final key = _pairingKeyController.text.trim();
    final sim = _simNumberController.text.trim();
    final userId = _getEffectiveUserId();

    await provider.saveSettings(
      pairingKey: key,
      simNumber: sim,
      networkOperator: provider.networkOperator,
      simSlot: provider.simSlot,
      userId: userId,
    );

    if (!mounted) return;
    AppSnackbar.showSuccess(
      context,
      'Relay configuration saved and synced with web portal.',
    );
  }

  Future<void> _handleManualSync() async {
    final provider = context.read<SmsGatewayRelayProvider>();
    final userId = _getEffectiveUserId();

    await provider.fetchUsage();
    final success = await provider.sendHeartbeat(
      isManual: true,
      userId: userId,
    );

    if (!mounted) return;
    if (success) {
      AppSnackbar.showInfo(
        context,
        'Relay heartbeat acknowledged. Outbox queue is up to date.',
      );
    } else {
      AppSnackbar.showError(
        context,
        'Could not synchronize with portal. Check internet connection.',
      );
    }
  }

  Future<void> _handleSendDirectTestSms() async {
    final provider = context.read<SmsGatewayRelayProvider>();
    final phone = _testPhoneController.text.trim();
    final message = _testMsgController.text.trim();

    if (phone.isEmpty || message.isEmpty) {
      AppSnackbar.showWarning(
        context,
        'Please enter recipient phone number and test message.',
      );
      return;
    }

    final res = await provider.sendDirectTestSms(
      phone: phone,
      message: message,
    );

    if (!mounted) return;
    if (res['success'] == true) {
      AppSnackbar.showSuccess(context, res['message']);
    } else {
      AppSnackbar.showError(context, res['message']);
    }
  }

  String _formatLastSync(DateTime? lastSync) {
    if (lastSync == null) return 'Never';
    final diff = DateTime.now().difference(lastSync);
    if (diff.inSeconds < 5) return 'Just now';
    if (diff.inSeconds < 60) return '${diff.inSeconds}s ago';
    return '${diff.inMinutes}m ago';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SmsGatewayRelayProvider>();

    // Update text fields if changed externally and user hasn't edited yet
    if (!_initializedControllers && !provider.isLoading) {
      _pairingKeyController.text = provider.pairingKey;
      _simNumberController.text = provider.simNumber;
      _initializedControllers = true;
    }

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text(
          'School SIM Gateway Relay',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w900,
            color: AppColors.deepForest,
            letterSpacing: 0,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColors.border, height: 1),
        ),
        actions: [
          IconButton(
            icon: provider.isManualSyncing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      color: AppColors.tealDark,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(
                    Icons.refresh_rounded,
                    color: AppColors.deepForest,
                    size: 20,
                  ),
            tooltip: 'Sync Relay & Check Outbox',
            onPressed: provider.isManualSyncing ? null : _handleManualSync,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: provider.isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.tealDark,
                strokeWidth: 2.5,
              ),
            )
          : RefreshIndicator(
              color: AppColors.tealDark,
              onRefresh: _handleManualSync,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Gateway Status & Toggle Card
                    _buildRelayStatusCard(provider),

                    const SizedBox(height: 12),

                    // 2. SIM Package Metrics Card
                    _buildMetricsCard(provider),

                    const SizedBox(height: 12),

                    // 3. Pairing & SIM Configuration Card
                    _buildConfigurationCard(provider),

                    const SizedBox(height: 12),

                    // 4. Direct SMS Dispatch Testing Card
                    _buildTestDispatchCard(provider),

                    if (provider.recentActivityLogs.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _buildActivityLogCard(provider.recentActivityLogs),
                    ],

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildRelayStatusCard(SmsGatewayRelayProvider provider) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: provider.isRelayActive
              ? AppColors.tealDark.withValues(alpha: 0.35)
              : AppColors.border,
        ),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: provider.isRelayActive
                      ? AppColors.tealDark.withValues(alpha: 0.08)
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.cell_tower_rounded,
                  color: provider.isRelayActive
                      ? AppColors.tealDark
                      : Colors.grey.shade600,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'SIM Gateway Relay',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.deepForest,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: provider.isRelayActive
                                ? AppColors.successGreen
                                : Colors.grey.shade400,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          provider.isRelayActive
                              ? 'ONLINE • Listening'
                              : 'STANDBY • Inactive',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: provider.isRelayActive
                                ? AppColors.tealDark
                                : Colors.grey.shade600,
                          ),
                        ),
                        if (provider.isRelayActive &&
                            provider.lastHeartbeatTime != null) ...[
                          Text(
                            ' (${_formatLastSync(provider.lastHeartbeatTime)})',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Switch(
                value: provider.isRelayActive,
                activeTrackColor: AppColors.tealDark.withValues(alpha: 0.5),
                activeThumbColor: AppColors.tealDark,
                onChanged: _handleToggleRelay,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              'Dispatches web SMS broadcasts directly through this phone SIM rather than paid third-party SMS routes.',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade700,
                height: 1.35,
              ),
            ),
          ),
          if (provider.isRelayActive) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 38,
              child: ElevatedButton.icon(
                onPressed: provider.isManualSyncing ? null : _handleManualSync,
                icon: provider.isManualSyncing
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.bolt_rounded, size: 16),
                label: Text(
                  provider.isManualSyncing
                      ? 'Checking Outbox...'
                      : 'Sync & Relay Outbox Now',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.tealDark,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetricsCard(SmsGatewayRelayProvider provider) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'SIM Usage & Capacity',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: AppColors.deepForest,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 2.5,
                ),
                decoration: BoxDecoration(
                  color: provider.networkOperator == 'NTC'
                      ? Colors.blue.shade50
                      : Colors.purple.shade50,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: provider.networkOperator == 'NTC'
                        ? Colors.blue.shade200
                        : Colors.purple.shade200,
                    width: 0.8,
                  ),
                ),
                child: Text(
                  '${provider.networkOperator} (Slot ${provider.simSlot})',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: provider.networkOperator == 'NTC'
                        ? Colors.blue.shade800
                        : Colors.purple.shade800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'EST. REMAINING',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade500,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${provider.estimatedRemaining}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.tealDark,
                      ),
                    ),
                    Text(
                      'Package Cap: ${provider.packCapacity}',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(width: 1, height: 36, color: AppColors.border),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RELAYED TODAY',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade500,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${provider.relayedToday}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.deepForest,
                      ),
                    ),
                    Text(
                      'Phone SIM dispatches',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildConfigurationCard(SmsGatewayRelayProvider provider) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.tealDark.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.phonelink_setup_rounded,
                  color: AppColors.tealDark,
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Gateway Pairing & SIM Setup',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: AppColors.deepForest,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Link this phone to your school portal using the pairing key from NexaEdu Web SMS Settings.',
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 12),

          // Pairing Key Input
          TextField(
            controller: _pairingKeyController,
            textCapitalization: TextCapitalization.characters,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              labelText: 'Gateway Pairing Key',
              hintText: 'e.g. GW-4C11A6E3 or GW-SUPERADMIN',
              prefixIcon: const Icon(
                Icons.vpn_key_rounded,
                size: 16,
                color: AppColors.tealDark,
              ),
              labelStyle: TextStyle(
                fontSize: 11.5,
                color: Colors.grey.shade700,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: AppColors.tealDark),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // SIM Number Input
          TextField(
            controller: _simNumberController,
            keyboardType: TextInputType.phone,
            style: const TextStyle(fontSize: 12.5),
            decoration: InputDecoration(
              labelText: 'SIM Phone Number',
              hintText: 'e.g. 9801234567',
              prefixIcon: const Icon(
                Icons.phone_android_rounded,
                size: 16,
                color: AppColors.tealDark,
              ),
              labelStyle: TextStyle(
                fontSize: 11.5,
                color: Colors.grey.shade700,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: AppColors.tealDark),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Operator & SIM Slot Selection
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Operator',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: ['NCELL', 'NTC'].map((op) {
                        final isSelected =
                            provider.networkOperator.toUpperCase() == op;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(
                              op,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? Colors.white
                                    : Colors.grey.shade700,
                              ),
                            ),
                            selected: isSelected,
                            selectedColor: AppColors.tealDark,
                            backgroundColor: Colors.grey.shade100,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 0,
                            ),
                            visualDensity: VisualDensity.compact,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                              side: BorderSide(
                                color: isSelected
                                    ? AppColors.tealDark
                                    : AppColors.border,
                              ),
                            ),
                            onSelected: (val) {
                              if (val) provider.setNetworkOperator(op);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SIM Slot',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [1, 2].map((slot) {
                        final isSelected = provider.simSlot == slot;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(
                              'Slot $slot',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? Colors.white
                                    : Colors.grey.shade700,
                              ),
                            ),
                            selected: isSelected,
                            selectedColor: AppColors.tealDark,
                            backgroundColor: Colors.grey.shade100,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 0,
                            ),
                            visualDensity: VisualDensity.compact,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                              side: BorderSide(
                                color: isSelected
                                    ? AppColors.tealDark
                                    : AppColors.border,
                              ),
                            ),
                            onSelected: (val) {
                              if (val) provider.setSimSlot(slot);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Save & Sync button
          SizedBox(
            width: double.infinity,
            height: 36,
            child: OutlinedButton.icon(
              onPressed: _handleSaveSettings,
              icon: const Icon(Icons.save_rounded, size: 15),
              label: const Text(
                'Save & Sync Pairing to Portal',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.tealDark,
                side: const BorderSide(color: AppColors.tealDark),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestDispatchCard(SmsGatewayRelayProvider provider) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.tealDark.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.send_to_mobile_rounded,
                  color: AppColors.tealDark,
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Test SIM SMS Dispatch',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: AppColors.deepForest,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _testPhoneController,
            keyboardType: TextInputType.phone,
            style: const TextStyle(fontSize: 12.5),
            decoration: InputDecoration(
              labelText: 'Recipient Mobile Number',
              hintText: '98XXXXXXXX',
              labelStyle: TextStyle(
                fontSize: 11.5,
                color: Colors.grey.shade700,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: AppColors.tealDark),
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _testMsgController,
            maxLines: 2,
            style: const TextStyle(fontSize: 12.5),
            decoration: InputDecoration(
              labelText: 'Test Message',
              labelStyle: TextStyle(
                fontSize: 11.5,
                color: Colors.grey.shade700,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: AppColors.tealDark),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 38,
            child: ElevatedButton.icon(
              onPressed: provider.isSendingTest
                  ? null
                  : _handleSendDirectTestSms,
              icon: provider.isSendingTest
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.send_rounded, size: 15),
              label: Text(
                provider.isSendingTest
                    ? 'Transmitting...'
                    : 'Dispatch Test SMS via Phone SIM',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.tealDark,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityLogCard(List<SmsRelayActivityLog> logs) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Relay Activity',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: AppColors.deepForest,
                ),
              ),
              Text(
                '${logs.length} events',
                style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 6),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: logs.length,
            separatorBuilder: (_, _) =>
                const Divider(height: 8, color: AppColors.border),
            itemBuilder: (context, index) {
              final log = logs[index];
              final DateTime time = log.time;

              return Row(
                children: [
                  Icon(
                    log.isDelivered
                        ? Icons.check_circle_rounded
                        : Icons.error_rounded,
                    size: 14,
                    color: log.isDelivered
                        ? AppColors.successGreen
                        : const Color(0xFFEF4444),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      log.phone,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.deepForest,
                      ),
                    ),
                  ),
                  Text(
                    '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:${time.second.toString().padLeft(2, '0')}',
                    style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
