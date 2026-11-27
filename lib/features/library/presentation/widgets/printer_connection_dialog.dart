import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../service/library_printer_service.dart';

class PrinterConnectionDialog extends StatefulWidget {
  final String institutionName;
  final Printer? currentPrinter;
  final ValueChanged<Printer?>? onPrinterSelected;

  const PrinterConnectionDialog({
    super.key,
    required this.institutionName,
    this.currentPrinter,
    this.onPrinterSelected,
  });

  static Future<Printer?> show(
    BuildContext context, {
    required String institutionName,
    Printer? currentPrinter,
  }) {
    return showDialog<Printer?>(
      context: context,
      barrierDismissible: true,
      builder: (_) => PrinterConnectionDialog(
        institutionName: institutionName,
        currentPrinter: currentPrinter,
      ),
    );
  }

  @override
  State<PrinterConnectionDialog> createState() =>
      _PrinterConnectionDialogState();
}

class _PrinterConnectionDialogState extends State<PrinterConnectionDialog>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  bool _isScanning = false;
  List<Printer> _discoveredPrinters = [];
  Printer? _selectedPrinter;
  SavedPrinterInfo? _savedPrinter;

  // Manual IP tab
  final TextEditingController _ipCtrl = TextEditingController();
  final TextEditingController _portCtrl = TextEditingController(text: '9100');
  final TextEditingController _customNameCtrl = TextEditingController();
  bool _isTestingSocket = false;
  NetworkPrinterTestResult? _socketTestResult;

  bool _isPrintingTest = false;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _selectedPrinter = widget.currentPrinter;
    _loadSavedAndScan();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _ipCtrl.dispose();
    _portCtrl.dispose();
    _customNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadSavedAndScan() async {
    final saved = await LibraryPrinterService.getSavedPrinter();
    if (mounted) {
      setState(() {
        _savedPrinter = saved;
      });
    }
    await _scanPrinters();
  }

  Future<void> _scanPrinters() async {
    if (_isScanning) return;
    setState(() {
      _isScanning = true;
    });

    try {
      final list = await LibraryPrinterService.discoverPrinters();
      if (mounted) {
        setState(() {
          _discoveredPrinters = list;
          // Match selected printer or saved printer if not explicitly set
          if (_selectedPrinter == null && list.isNotEmpty) {
            if (_savedPrinter != null) {
              final match = list
                  .where((p) => p.url == _savedPrinter!.url)
                  .firstOrNull;
              _selectedPrinter = match ?? list.first;
            } else {
              _selectedPrinter =
                  list.where((p) => p.isDefault).firstOrNull ?? list.first;
            }
          }
        });
      }
    } catch (e) {
      debugPrint('[PrinterConnectionDialog] Scan error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isScanning = false;
        });
      }
    }
  }

  Future<void> _testIpConnection() async {
    final ip = _ipCtrl.text.replaceAll('-', '.').trim();
    _ipCtrl.text = ip;
    final port = int.tryParse(_portCtrl.text.trim()) ?? 9100;

    if (ip.isEmpty) {
      AppSnackbar.showWarning(
        context,
        'Please enter a valid IP address or hostname',
      );
      return;
    }

    setState(() {
      _isTestingSocket = true;
      _socketTestResult = null;
    });

    final result = await LibraryPrinterService.testNetworkSocket(
      ip,
      port: port,
    );

    if (mounted) {
      setState(() {
        _isTestingSocket = false;
        _socketTestResult = result;
      });
    }
  }

  Future<void> _saveManualNetworkPrinter() async {
    final ip = _ipCtrl.text.replaceAll('-', '.').trim();
    _ipCtrl.text = ip;
    final port = int.tryParse(_portCtrl.text.trim()) ?? 9100;
    if (ip.isEmpty) {
      AppSnackbar.showWarning(context, 'Please enter an IP address first');
      return;
    }

    final customName = _customNameCtrl.text.trim().isNotEmpty
        ? _customNameCtrl.text.trim()
        : 'Network Printer ($ip)';

    final manualPrinter = Printer(
      url: 'tcp://$ip:$port',
      name: customName,
      model: 'Raw TCP Port $port',
      location: 'IP: $ip:$port',
      isAvailable: true,
    );

    await LibraryPrinterService.saveDefaultPrinter(manualPrinter);

    if (mounted) {
      setState(() {
        _selectedPrinter = manualPrinter;
        _savedPrinter = SavedPrinterInfo(
          url: manualPrinter.url,
          name: manualPrinter.name,
          model: manualPrinter.model,
          location: manualPrinter.location,
        );
      });
      AppSnackbar.showSuccess(context, 'Saved $customName as default printer');
    }
  }

  Future<void> _selectPrinter(Printer printer) async {
    setState(() {
      _selectedPrinter = printer;
    });
    await LibraryPrinterService.saveDefaultPrinter(printer);
    final saved = await LibraryPrinterService.getSavedPrinter();
    if (mounted) {
      setState(() {
        _savedPrinter = saved;
      });
      AppSnackbar.showSuccess(context, 'Connected to ${printer.name}');
    }
  }

  Future<void> _clearSavedPrinter() async {
    await LibraryPrinterService.clearDefaultPrinter();
    if (mounted) {
      setState(() {
        _savedPrinter = null;
        _selectedPrinter = null;
      });
      AppSnackbar.showInfo(
        context,
        'Default printer cleared. System dialog will be used.',
      );
    }
  }

  Future<void> _runTestPrint() async {
    setState(() {
      _isPrintingTest = true;
    });

    final ok = await LibraryPrinterService.printTestLabel(
      context: context,
      institutionName: widget.institutionName,
      targetPrinter: _selectedPrinter,
    );

    if (mounted) {
      setState(() {
        _isPrintingTest = false;
      });
      if (ok) {
        AppSnackbar.showSuccess(
          context,
          'Test barcode sticker sent to printer!',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.white,
      clipBehavior: Clip.antiAlias,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580, maxHeight: 720),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            _buildHeader(),

            // Active / Connected Printer Card
            _buildActivePrinterCard(),

            // Tab Bar
            Container(
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: TabBar(
                controller: _tabCtrl,
                labelColor: AppColors.deepForest,
                unselectedLabelColor: AppColors.textMuted,
                labelStyle: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
                indicatorColor: AppColors.deepForest,
                indicatorWeight: 2.5,
                tabs: const [
                  Tab(
                    icon: Icon(Icons.print_rounded, size: 18),
                    text: 'Discovered Printers',
                  ),
                  Tab(
                    icon: Icon(Icons.settings_ethernet_rounded, size: 18),
                    text: 'Network IP Scanner',
                  ),
                ],
              ),
            ),

            // Tab Content
            Expanded(
              child: ClipRect(
                child: TabBarView(
                  controller: _tabCtrl,
                  children: [
                    _buildDiscoveredPrintersTab(),
                    _buildManualIpTab(),
                  ],
                ),
              ),
            ),

            // Bottom Actions
            _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.deepForest.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.print_outlined,
              color: AppColors.deepForest,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Printer Setup & Scanner',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.deepForest,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Scan network or connect wireless/USB barcode printer',
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.close_rounded,
              size: 20,
              color: AppColors.textMuted,
            ),
            onPressed: () => Navigator.of(context).pop(_selectedPrinter),
          ),
        ],
      ),
    );
  }

  Widget _buildActivePrinterCard() {
    final hasPrinter = _selectedPrinter != null;
    final isSaved =
        _savedPrinter != null && _selectedPrinter?.url == _savedPrinter?.url;

    if (!hasPrinter) {
      return Container(
        margin: const EdgeInsets.fromLTRB(16, 10, 16, 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.amber.shade700,
              ),
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'No printer selected — System print dialog will be used',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepForest,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.deepForest.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.deepForest.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.green.shade600,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selectedPrinter!.name,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.deepForest,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      _selectedPrinter!.model ?? _selectedPrinter!.url,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textMuted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (isSaved)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.deepForest.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'DEFAULT',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: AppColors.deepForest,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: _isPrintingTest
                      ? const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.qr_code_2_rounded, size: 15),
                  label: const Text(
                    'Print Test Label',
                    style: TextStyle(fontSize: 11),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.deepForest,
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  onPressed: _isPrintingTest ? null : _runTestPrint,
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red.shade700,
                  side: BorderSide(color: Colors.red.withValues(alpha: 0.2)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                onPressed: _clearSavedPrinter,
                child: const Text('Reset', style: TextStyle(fontSize: 11)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDiscoveredPrintersTab() {
    return Column(
      children: [
        // Scan Toolbar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Found ${_discoveredPrinters.length} available printer(s)',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              TextButton.icon(
                onPressed: _isScanning ? null : _scanPrinters,
                icon: _isScanning
                    ? const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.deepForest,
                        ),
                      )
                    : const Icon(Icons.refresh_rounded, size: 15),
                label: Text(
                  _isScanning ? 'Scanning...' : 'Scan Again',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.deepForest,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                ),
              ),
            ],
          ),
        ),

        // List
        Expanded(
          child: _isScanning && _discoveredPrinters.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: AppColors.deepForest),
                      SizedBox(height: 12),
                      Text(
                        'Scanning local network & paired printers...',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                )
              : _discoveredPrinters.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.print_disabled_outlined,
                          size: 42,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'No local printers found',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Make sure your thermal/label printer is switched on and connected to the same Wi-Fi network, or enter its IP address in the Network IP Scanner tab.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: _discoveredPrinters.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, idx) {
                    final p = _discoveredPrinters[idx];
                    final isSelected = _selectedPrinter?.url == p.url;

                    return InkWell(
                      onTap: () => _selectPrinter(p),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.deepForest.withValues(alpha: 0.05)
                              : AppColors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.deepForest
                                : AppColors.border,
                            width: isSelected ? 1.5 : 1.0,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.deepForest
                                    : AppColors.deepForest.withValues(
                                        alpha: 0.08,
                                      ),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Icon(
                                Icons.print_rounded,
                                size: 18,
                                color: isSelected
                                    ? AppColors.white
                                    : AppColors.deepForest,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          p.name,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: isSelected
                                                ? FontWeight.w800
                                                : FontWeight.w600,
                                            color: AppColors.textPrimary,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (p.isDefault)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 5,
                                            vertical: 1.5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.blue.withValues(
                                              alpha: 0.1,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                          child: const Text(
                                            'OS Default',
                                            style: TextStyle(
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.blue,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    p.model ?? p.url,
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      color: AppColors.textMuted,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (isSelected)
                              const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.deepForest,
                                size: 20,
                              )
                            else
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.deepForest,
                                  foregroundColor: AppColors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  elevation: 0,
                                ),
                                onPressed: () => _selectPrinter(p),
                                child: const Text(
                                  'Connect',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildManualIpTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Direct Network Printer Connection',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppColors.deepForest,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Connect directly to wireless or Ethernet printers via their local static IP address.',
            style: TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
          const SizedBox(height: 14),

          // IP Address Field
          const Text(
            'PRINTER IP ADDRESS',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: AppColors.textMuted,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _ipCtrl,
            keyboardType: TextInputType.text,
            decoration: InputDecoration(
              hintText: 'e.g. 192.168.1.150',
              prefixIcon: const Icon(Icons.router_outlined, size: 18),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Port & Presets
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'PORT',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textMuted,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _portCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: '9100',
                        prefixIcon: const Icon(Icons.numbers_rounded, size: 18),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    ChoiceChip(
                      label: const Text(
                        '9100 RAW (POS/Thermal)',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      selected: _portCtrl.text == '9100',
                      selectedColor: AppColors.deepForest.withValues(
                        alpha: 0.15,
                      ),
                      padding: EdgeInsets.zero,
                      onSelected: (_) =>
                          setState(() => _portCtrl.text = '9100'),
                    ),
                    ChoiceChip(
                      label: const Text(
                        '631 IPP',
                        style: TextStyle(fontSize: 10),
                      ),
                      selected: _portCtrl.text == '631',
                      selectedColor: AppColors.deepForest.withValues(
                        alpha: 0.15,
                      ),
                      padding: EdgeInsets.zero,
                      onSelected: (_) => setState(() => _portCtrl.text = '631'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            '• Thermal ESC/POS printers (80-VIII-UL, EPSON, Xprinter) listen on Port 9100.',
            style: TextStyle(
              fontSize: 10,
              color: AppColors.textMuted,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 12),

          // Custom Display Name
          const Text(
            'PRINTER NAME (OPTIONAL)',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: AppColors.textMuted,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _customNameCtrl,
            decoration: InputDecoration(
              hintText: 'e.g. Library Desk TSC Thermal',
              prefixIcon: const Icon(Icons.edit_note_rounded, size: 18),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Ping / Test Socket button
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: _isTestingSocket
                      ? const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.deepForest,
                          ),
                        )
                      : const Icon(Icons.network_ping_rounded, size: 16),
                  label: Text(
                    _isTestingSocket
                        ? 'Pinging IP...'
                        : 'Test Connection / Ping',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.deepForest,
                    side: const BorderSide(color: AppColors.deepForest),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: _isTestingSocket ? null : _testIpConnection,
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                icon: const Icon(Icons.save_rounded, size: 16),
                label: const Text(
                  'Save & Select',
                  style: TextStyle(fontSize: 11.5),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.deepForest,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                onPressed: _saveManualNetworkPrinter,
              ),
            ],
          ),

          // Socket diagnostic feedback box
          if (_socketTestResult != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _socketTestResult!.isSuccess
                    ? Colors.green.withValues(alpha: 0.1)
                    : Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _socketTestResult!.isSuccess
                      ? Colors.green.shade400
                      : Colors.red.shade300,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        _socketTestResult!.isSuccess
                            ? Icons.check_circle_rounded
                            : Icons.error_outline_rounded,
                        size: 18,
                        color: _socketTestResult!.isSuccess
                            ? Colors.green.shade800
                            : Colors.red.shade800,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _socketTestResult!.message,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _socketTestResult!.isSuccess
                                ? Colors.green.shade900
                                : Colors.red.shade900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (!_socketTestResult!.isSuccess &&
                      _portCtrl.text != '9100') ...[
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.swap_horiz_rounded, size: 15),
                      label: const Text(
                        'Switch to Port 9100 (Thermal Port) & Ping',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.deepForest,
                        foregroundColor: AppColors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        elevation: 0,
                      ),
                      onPressed: () {
                        setState(() {
                          _portCtrl.text = '9100';
                        });
                        _testIpConnection();
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(_selectedPrinter),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textMuted,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            child: const Text('Close'),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deepForest,
              foregroundColor: AppColors.white,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 0,
            ),
            onPressed: () => Navigator.of(context).pop(_selectedPrinter),
            child: const Text(
              'Done',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
