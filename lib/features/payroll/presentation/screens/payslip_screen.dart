import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../model/payslip_model.dart';

class PayslipScreen extends StatelessWidget {
  final PayslipModel payslip;

  const PayslipScreen({super.key, required this.payslip});

  @override
  Widget build(BuildContext context) {
    final isPaid = payslip.status.toLowerCase() == 'paid';
    final issueDateStr =
        '${payslip.issueDate.year}-${payslip.issueDate.month.toString().padLeft(2, '0')}-${payslip.issueDate.day.toString().padLeft(2, '0')}';
    final grossEarnings = payslip.basicSalary + payslip.allowances;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: AppColors.border),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.deepForest,
            size: 18,
          ),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          'Payslip — ${payslip.month}',
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w900,
            color: AppColors.deepForest,
            letterSpacing: 0,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Download PDF',
            icon: const Icon(
              Icons.download_outlined,
              color: AppColors.deepForest,
              size: 20,
            ),
            onPressed: () {
              AppSnackbar.showInfo(
                context,
                'Downloading statement for ${payslip.month}...',
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          children: [
            // Statement Card (White, hairline border, no shadows)
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header Banner
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'NexaEDU Academy',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0F172A),
                                  letterSpacing: -0.2,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Official Remuneration Advice',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isPaid
                                ? const Color(0xFFE6F4EA)
                                : const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            payslip.status.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: isPaid
                                  ? const Color(0xFF005C4A)
                                  : const Color(0xFFB45309),
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFE2E8F0),
                  ),

                  // Metadata 2x2 Grid
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _MetaItem(
                                label: 'Voucher Ref',
                                value: '#${payslip.id.toUpperCase()}',
                              ),
                            ),
                            Expanded(
                              child: _MetaItem(
                                label: 'Pay Period',
                                value: payslip.month,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _MetaItem(
                                label: 'Employee ID',
                                value: payslip.userId.isNotEmpty
                                    ? payslip.userId
                                    : 'STAFF-001',
                              ),
                            ),
                            Expanded(
                              child: _MetaItem(
                                label: 'Disbursement Date',
                                value: issueDateStr,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFE2E8F0),
                  ),

                  // Earnings Breakdown
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'EARNINGS & ALLOWANCES',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF475569),
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _LineRow(
                          label: 'Basic Salary',
                          amount:
                              'Rs. ${payslip.basicSalary.toStringAsFixed(2)}',
                        ),
                        _LineRow(
                          label: 'Special Allowances',
                          amount:
                              '+Rs. ${payslip.allowances.toStringAsFixed(2)}',
                          amountColor: const Color(0xFF008565),
                        ),
                        const Divider(
                          height: 14,
                          thickness: 1,
                          color: Color(0xFFF1F5F9),
                        ),
                        _LineRow(
                          label: 'Gross Earnings',
                          amount: 'Rs. ${grossEarnings.toStringAsFixed(2)}',
                          isBold: true,
                        ),
                      ],
                    ),
                  ),

                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFE2E8F0),
                  ),

                  // Deductions Breakdown
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'DEDUCTIONS & WITHHOLDINGS',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF475569),
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _LineRow(
                          label: 'TDS & Institutional Deductions',
                          amount:
                              '-Rs. ${payslip.deductions.toStringAsFixed(2)}',
                          amountColor: const Color(0xFFDC2626),
                        ),
                        const Divider(
                          height: 14,
                          thickness: 1,
                          color: Color(0xFFF1F5F9),
                        ),
                        _LineRow(
                          label: 'Total Deductions',
                          amount:
                              'Rs. ${payslip.deductions.toStringAsFixed(2)}',
                          isBold: true,
                        ),
                      ],
                    ),
                  ),

                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFE2E8F0),
                  ),

                  // Net Take-Home Highlight
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: const Color(0xFF005C4A),
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'NET TAKE-HOME SALARY',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF005C4A),
                                  letterSpacing: 0.3,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Disbursed via Direct Bank Transfer',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'Rs. ${payslip.netSalary.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF005C4A),
                              letterSpacing: -0.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Official Footer note
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    child: Text(
                      'This is a system-generated salary statement from NexaEDU ERP. It requires no signature or physical stamp.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: Colors.grey.shade500,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Download PDF Primary Button
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton.icon(
                onPressed: () {
                  AppSnackbar.showInfo(context, 'Downloading statement PDF...');
                },
                icon: const Icon(Icons.download_rounded, size: 18),
                label: const Text(
                  'Download Statement PDF',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.deepForest,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            color: Color(0xFF64748B),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow({
    required this.label,
    required this.amount,
    this.isBold = false,
    this.amountColor,
  });

  final String label;
  final String amount;
  final bool isBold;
  final Color? amountColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
              color: isBold ? const Color(0xFF0F172A) : const Color(0xFF475569),
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
              color:
                  amountColor ??
                  (isBold ? const Color(0xFF0F172A) : const Color(0xFF1E293B)),
            ),
          ),
        ],
      ),
    );
  }
}
