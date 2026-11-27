import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../model/student_fee_model.dart';
import '../../provider/student_fee_provider.dart';
import '../../../profile/provider/profile_provider.dart';
import '../widgets/official_fee_receipt_dialog.dart';

class StudentFeesScreen extends StatefulWidget {
  const StudentFeesScreen({super.key});

  @override
  State<StudentFeesScreen> createState() => _StudentFeesScreenState();
}

class _StudentFeesScreenState extends State<StudentFeesScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final p = context.read<StudentFeeProvider>();
        if (p.feesData == null) {
          p.fetchFees();
        }
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _copyToClipboard(String text, String label) {
    if (text.isEmpty) return;
    Clipboard.setData(ClipboardData(text: text));
    AppSnackbar.showSuccess(context, '$label copied to clipboard');
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '—';
    try {
      final dt = DateTime.parse(raw);
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]}, ${dt.year}';
    } catch (_) {
      return raw;
    }
  }

  String _formatCurrency(double amount) {
    return 'Rs. ${amount.toStringAsFixed(amount.truncateToDouble() == amount ? 0 : 2)}';
  }

  void _showOfficialReceipt({FeePayment? payment, FeeInvoice? invoice}) {
    final feeProvider = context.read<StudentFeeProvider>();
    final profileProvider = context.read<ProfileProvider>();

    FeePayment? matchedPayment = payment;
    if (matchedPayment == null && invoice != null) {
      try {
        matchedPayment = feeProvider.payments.firstWhere(
          (p) =>
              p.invoiceNumber.toLowerCase() ==
                  invoice.invoiceNumber.toLowerCase() ||
              (p.invoiceNumber.isNotEmpty &&
                  invoice.invoiceNumber.isNotEmpty &&
                  p.invoiceNumber.replaceAll(RegExp(r'[^0-9]'), '') ==
                      invoice.invoiceNumber.replaceAll(RegExp(r'[^0-9]'), '')),
        );
      } catch (_) {}
    }

    FeeInvoice? matchedInvoice = invoice;
    if (matchedInvoice == null && payment != null) {
      try {
        matchedInvoice = feeProvider.invoices.firstWhere(
          (inv) =>
              inv.invoiceNumber.toLowerCase() ==
              payment.invoiceNumber.toLowerCase(),
        );
      } catch (_) {}
    }

    OfficialFeeReceiptDialog.show(
      context,
      payment: matchedPayment,
      invoice: matchedInvoice,
      profile: profileProvider.profile,
      studentProfile: profileProvider.studentProfile,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudentFeeProvider>();
    final summary = provider.summary;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.deepForest,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Fees & Payments',
          style: TextStyle(
            color: AppColors.deepForest,
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.refresh_rounded,
              color: AppColors.deepForest,
              size: 20,
            ),
            onPressed: () => context.read<StudentFeeProvider>().fetchFees(),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.deepForest,
          onRefresh: () => context.read<StudentFeeProvider>().fetchFees(),
          child: provider.isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.deepForest),
                )
              : provider.errorMessage != null && provider.feesData == null
              ? _buildErrorUI(provider.errorMessage!)
              : Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 6.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. KPI Financial Summary Cards
                      _buildSummaryCards(summary),
                      const SizedBox(height: 12),

                      // 2. Segmented 3-Way Tab Switcher
                      _buildTabSwitcher(provider),
                      const SizedBox(height: 10),

                      // 3. Search & Filter Bar (for Invoices & Payments)
                      if (provider.activeTab != 2) ...[
                        _buildSearchAndFilterBar(provider),
                        const SizedBox(height: 10),
                      ],

                      // 4. Tab Content Area
                      Expanded(
                        child: provider.activeTab == 0
                            ? _buildInvoicesTab(provider)
                            : provider.activeTab == 1
                            ? _buildPaymentsTab(provider)
                            : _buildScholarshipsTab(summary),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  // --- Financial Summary Cards ---
  Widget _buildSummaryCards(FeeSummary summary) {
    final balance = summary.balance;
    final isDue = balance > 0;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              // Remaining Balance (Prominent)
              Expanded(
                flex: 6,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDue
                        ? const Color(0xFFFEF2F2)
                        : const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isDue
                          ? const Color(0xFFFECACA)
                          : const Color(0xFFA7F3D0),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isDue
                                ? Icons.pending_actions_rounded
                                : Icons.check_circle_rounded,
                            size: 15,
                            color: isDue
                                ? const Color(0xFFDC2626)
                                : const Color(0xFF059669),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            isDue ? 'OUTSTANDING DUE' : 'BALANCE CLEARED',
                            style: TextStyle(
                              color: isDue
                                  ? const Color(0xFFDC2626)
                                  : const Color(0xFF059669),
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _formatCurrency(balance.abs()),
                        style: TextStyle(
                          color: isDue
                              ? const Color(0xFF991B1B)
                              : const Color(0xFF065F46),
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Total Billed & Paid Mini Column
              Expanded(
                flex: 5,
                child: Column(
                  children: [
                    _buildMiniMetricTile(
                      label: 'Total Billed',
                      value: _formatCurrency(summary.totalBilled),
                      icon: Icons.receipt_long_rounded,
                      color: AppColors.deepForest,
                    ),
                    const SizedBox(height: 6),
                    _buildMiniMetricTile(
                      label: 'Total Paid',
                      value: _formatCurrency(summary.totalPaid),
                      icon: Icons.payments_outlined,
                      color: const Color(0xFF059669),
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

  Widget _buildMiniMetricTile({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    color: color,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- Segmented 3-Way Tab Switcher ---
  Widget _buildTabSwitcher(StudentFeeProvider provider) {
    final active = provider.activeTab;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildTabButton(
              provider: provider,
              index: 0,
              icon: Icons.receipt_outlined,
              label: 'Invoices (${provider.invoices.length})',
              isSelected: active == 0,
            ),
          ),
          Expanded(
            child: _buildTabButton(
              provider: provider,
              index: 1,
              icon: Icons.history_rounded,
              label: 'Payments (${provider.payments.length})',
              isSelected: active == 1,
            ),
          ),
          Expanded(
            child: _buildTabButton(
              provider: provider,
              index: 2,
              icon: Icons.card_giftcard_rounded,
              label: 'Scholarship',
              isSelected: active == 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton({
    required StudentFeeProvider provider,
    required int index,
    required IconData icon,
    required String label,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () => provider.setActiveTab(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.deepForest : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? Colors.white : AppColors.deepForest,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.deepForest,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Search & Filter Bar ---
  Widget _buildSearchAndFilterBar(StudentFeeProvider provider) {
    return Column(
      children: [
        // Search TextField
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: TextField(
            controller: _searchController,
            onChanged: (val) => provider.setSearchQuery(val),
            decoration: InputDecoration(
              hintText: provider.activeTab == 0
                  ? 'Search invoice number...'
                  : 'Search receipt number or method...',
              hintStyle: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.textMuted,
                size: 18,
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(
                        Icons.clear,
                        size: 16,
                        color: AppColors.textMuted,
                      ),
                      onPressed: () {
                        _searchController.clear();
                        provider.setSearchQuery('');
                      },
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),

        // Filter chips for Invoices
        if (provider.activeTab == 0) ...[
          const SizedBox(height: 8),
          Row(
            children: ['All', 'Unpaid', 'Paid'].map((filter) {
              final isSel = provider.invoiceFilter == filter;
              return Padding(
                padding: const EdgeInsets.only(right: 6.0),
                child: ChoiceChip(
                  label: Text(
                    filter,
                    style: TextStyle(
                      color: isSel ? Colors.white : AppColors.deepForest,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  selected: isSel,
                  onSelected: (_) => provider.setInvoiceFilter(filter),
                  selectedColor: AppColors.deepForest,
                  backgroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                    side: BorderSide(
                      color: isSel ? AppColors.deepForest : AppColors.border,
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 0,
                  ),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  // --- Tab 1: Invoices List ---
  Widget _buildInvoicesTab(StudentFeeProvider provider) {
    final list = provider.filteredInvoices;

    if (list.isEmpty) {
      return _buildEmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'No Invoices Found',
        subtitle: 'No fee invoices match the selected filter.',
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final inv = list[index];
        return _buildInvoiceCard(inv);
      },
    );
  }

  Widget _buildInvoiceCard(FeeInvoice invoice) {
    final isPaid = invoice.isPaid;
    final isPartial = invoice.isPartial;

    Color statusBg = const Color(0xFFFEF2F2);
    Color statusColor = const Color(0xFFDC2626);
    Color statusBorder = const Color(0xFFFECACA);

    if (isPaid) {
      statusBg = const Color(0xFFECFDF5);
      statusColor = const Color(0xFF059669);
      statusBorder = const Color(0xFFA7F3D0);
    } else if (isPartial) {
      statusBg = const Color(0xFFEFF6FF);
      statusColor = const Color(0xFF2563EB);
      statusBorder = const Color(0xFFBFDBFE);
    }

    return InkWell(
      onTap: () => _showInvoiceDetailsSheet(invoice),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            // Top Row: Invoice Number & Status Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.description_outlined,
                        size: 16,
                        color: AppColors.deepForest,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              invoice.invoiceNumber,
                              style: const TextStyle(
                                color: AppColors.deepForest,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(width: 4),
                            InkWell(
                              onTap: () => _copyToClipboard(
                                invoice.invoiceNumber,
                                'Invoice number',
                              ),
                              child: const Icon(
                                Icons.copy_rounded,
                                size: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Due: ${_formatDate(invoice.dueDate)}',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: statusBorder),
                  ),
                  child: Text(
                    invoice.status.toUpperCase(),
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(color: AppColors.border, height: 1),
            const SizedBox(height: 8),

            // Financial Breakdown Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildAmountColumn(
                  'Total Billed',
                  _formatCurrency(invoice.totalAmount),
                  AppColors.deepForest,
                ),
                _buildAmountColumn(
                  'Paid',
                  _formatCurrency(invoice.paidAmount),
                  const Color(0xFF059669),
                ),
                _buildAmountColumn(
                  'Due',
                  _formatCurrency(invoice.dueAmount),
                  invoice.dueAmount > 0
                      ? const Color(0xFFDC2626)
                      : const Color(0xFF059669),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 12,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountColumn(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  // --- Tab 2: Payments List ---
  Widget _buildPaymentsTab(StudentFeeProvider provider) {
    final list = provider.filteredPayments;

    if (list.isEmpty) {
      return _buildEmptyState(
        icon: Icons.payment_outlined,
        title: 'No Payments Recorded',
        subtitle: 'No payment transactions found in your records.',
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final payment = list[index];
        return _buildPaymentCard(payment);
      },
    );
  }

  Widget _buildPaymentCard(FeePayment payment) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showOfficialReceipt(payment: payment),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF059669),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            payment.receiptNumber,
                            style: const TextStyle(
                              color: AppColors.deepForest,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        InkWell(
                          onTap: () => _copyToClipboard(
                            payment.receiptNumber,
                            'Receipt number',
                          ),
                          child: const Icon(
                            Icons.copy_rounded,
                            size: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            payment.paymentMethod.toUpperCase(),
                            style: const TextStyle(
                              color: Color(0xFF475569),
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _formatDate(payment.paidAt),
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _formatCurrency(payment.amount),
                    style: const TextStyle(
                      color: Color(0xFF059669),
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View Receipt',
                        style: TextStyle(
                          color: AppColors.deepForest,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 2),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 9,
                        color: AppColors.deepForest,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Tab 3: Scholarships & Concessions ---
  Widget _buildScholarshipsTab(FeeSummary summary) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      children: [
        // Fee Structure Info Card
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 16,
                    color: AppColors.deepForest,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Fee Structure Profile',
                    style: TextStyle(
                      color: AppColors.deepForest,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Divider(color: AppColors.border, height: 1),
              const SizedBox(height: 8),
              _buildDetailRow(
                'Structure Name',
                summary.feeStructureName.isNotEmpty
                    ? summary.feeStructureName
                    : 'Default Grade Structure',
              ),
              if (summary.totalAmount > 0)
                _buildDetailRow(
                  'Annual Plan Value',
                  _formatCurrency(summary.totalAmount),
                ),
              _buildDetailRow(
                'Total Discounts Availed',
                _formatCurrency(summary.totalDiscount),
                isHighlighted: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Scholarship Status Card
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBEB),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFFDE68A)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.stars_rounded, color: Color(0xFFB45309), size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Active Scholarship',
                    style: TextStyle(
                      color: Color(0xFF92400E),
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (summary.hasScholarship) ...[
                _buildDetailRow(
                  'Scholarship Name',
                  summary.scholarshipName,
                  textColor: const Color(0xFF92400E),
                ),
                if (summary.scholarshipValue > 0)
                  _buildDetailRow(
                    'Value / Grant',
                    _formatCurrency(summary.scholarshipValue),
                    textColor: const Color(0xFF92400E),
                  ),
              ] else ...[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4.0),
                  child: Text(
                    'No special scholarship is currently applied to your account.',
                    style: TextStyle(color: Color(0xFFB45309), fontSize: 11.5),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Fee Concession Card
        if (summary.hasConcession)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFBBF7D0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.percent_rounded,
                      color: Color(0xFF15803D),
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Fee Concession',
                      style: TextStyle(
                        color: Color(0xFF15803D),
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (summary.concessionPercentage > 0)
                  _buildDetailRow(
                    'Concession Rate',
                    '${summary.concessionPercentage.toStringAsFixed(1)}%',
                    textColor: const Color(0xFF15803D),
                  ),
                if (summary.concessionAmount > 0)
                  _buildDetailRow(
                    'Concession Amount',
                    _formatCurrency(summary.concessionAmount),
                    textColor: const Color(0xFF15803D),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    bool isHighlighted = false,
    Color? textColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5),
          ),
          Text(
            value,
            style: TextStyle(
              color:
                  textColor ??
                  (isHighlighted
                      ? const Color(0xFF059669)
                      : AppColors.deepForest),
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // --- Modal Bottom Sheet: Itemized Invoice Breakdown ---
  void _showInvoiceDetailsSheet(FeeInvoice invoice) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag Handle
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Title Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            invoice.invoiceNumber,
                            style: const TextStyle(
                              color: AppColors.deepForest,
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(width: 6),
                          InkWell(
                            onTap: () => _copyToClipboard(
                              invoice.invoiceNumber,
                              'Invoice number',
                            ),
                            child: const Icon(
                              Icons.copy_rounded,
                              size: 14,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Due Date: ${_formatDate(invoice.dueDate)}',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: invoice.isPaid
                          ? const Color(0xFFECFDF5)
                          : const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: invoice.isPaid
                            ? const Color(0xFFA7F3D0)
                            : const Color(0xFFFECACA),
                      ),
                    ),
                    child: Text(
                      invoice.status.toUpperCase(),
                      style: TextStyle(
                        color: invoice.isPaid
                            ? const Color(0xFF059669)
                            : const Color(0xFFDC2626),
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(color: AppColors.border, height: 1),
              const SizedBox(height: 10),

              // Accepted Channels Banner
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 14,
                      color: AppColors.tealDark,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Accepted: eSewa • Khalti • ConnectIPS • Bank Deposit',
                        style: TextStyle(
                          color: AppColors.deepForest,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Itemized Heads Breakdown
              const Text(
                'Fee Head Breakdown',
                style: TextStyle(
                  color: AppColors.deepForest,
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              if (invoice.items.isNotEmpty) ...[
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    itemCount: invoice.items.length,
                    separatorBuilder: (_, _) =>
                        const Divider(color: Color(0xFFF1F5F9), height: 8),
                    itemBuilder: (context, idx) {
                      final item = invoice.items[idx];
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            item.headName,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            _formatCurrency(item.amount),
                            style: const TextStyle(
                              color: AppColors.deepForest,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ] else ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Tuition & Academic Charges',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      _formatCurrency(invoice.subtotal),
                      style: const TextStyle(
                        color: AppColors.deepForest,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 12),
              const Divider(color: AppColors.border, height: 1),
              const SizedBox(height: 8),

              // Summary Calculations
              if (invoice.scholarshipAmount > 0)
                _buildDetailRow(
                  'Scholarship Deduction',
                  '- ${_formatCurrency(invoice.scholarshipAmount)}',
                  textColor: const Color(0xFF059669),
                ),
              if (invoice.concessionAmount > 0)
                _buildDetailRow(
                  'Concession Discount',
                  '- ${_formatCurrency(invoice.concessionAmount)}',
                  textColor: const Color(0xFF059669),
                ),
              if (invoice.extraCharges > 0)
                _buildDetailRow(
                  'Extra Charges / Late Fee',
                  '+ ${_formatCurrency(invoice.extraCharges)}',
                  textColor: const Color(0xFFDC2626),
                ),
              if (invoice.taxAmount > 0)
                _buildDetailRow(
                  'Taxes',
                  '+ ${_formatCurrency(invoice.taxAmount)}',
                ),

              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Invoiced Amount',
                    style: TextStyle(
                      color: AppColors.deepForest,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    _formatCurrency(invoice.totalAmount),
                    style: const TextStyle(
                      color: AppColors.deepForest,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Remaining Outstanding',
                    style: TextStyle(
                      color: Color(0xFFDC2626),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    _formatCurrency(invoice.dueAmount),
                    style: const TextStyle(
                      color: Color(0xFFDC2626),
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Pay Online / View Receipt Action Buttons
              if (invoice.dueAmount > 0) ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF047857),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.payment_rounded, size: 18),
                    label: Text(
                      'Pay Online (${_formatCurrency(invoice.dueAmount)})',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    onPressed: () async {
                      final baseOrigin = ApiEndpoints.baseUrl.replaceFirst(
                        '/api/v1',
                        '',
                      );
                      final paymentLink = '$baseOrigin/pay/${invoice.id}';
                      final url = Uri.parse(paymentLink);
                      if (await canLaunchUrl(url)) {
                        await launchUrl(
                          url,
                          mode: LaunchMode.externalApplication,
                        );
                      } else {
                        if (context.mounted) {
                          _copyToClipboard(paymentLink, 'Payment link');
                        }
                      }
                    },
                  ),
                ),
                const SizedBox(height: 8),
                if (invoice.paidAmount > 0) ...[
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.deepForest,
                        side: const BorderSide(color: AppColors.border),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: const Icon(Icons.receipt_long_rounded, size: 18),
                      label: const Text(
                        'View Partial Payment Receipt',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        _showOfficialReceipt(invoice: invoice);
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ] else ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.deepForest,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.receipt_long_rounded, size: 18),
                    label: const Text(
                      'View & Download Official Receipt',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      _showOfficialReceipt(invoice: invoice);
                    },
                  ),
                ),
                const SizedBox(height: 8),
              ],

              // Close Button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.deepForest,
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Close Details',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- Empty and Error States ---
  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 40),
        Center(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border),
                ),
                child: Icon(icon, size: 32, color: AppColors.textMuted),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.deepForest,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildErrorUI(String errorMsg) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 40),
        Center(
          child: Container(
            padding: const EdgeInsets.all(16.0),
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: Colors.red,
                  size: 36,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Could Not Load Fees',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  errorMsg,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.deepForest,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  onPressed: () =>
                      context.read<StudentFeeProvider>().fetchFees(),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
